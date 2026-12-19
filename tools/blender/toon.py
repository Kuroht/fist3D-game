"""Gives every mesh a toon material: its texture colour lit in three flat
bands (pixel art shades in steps, not smooth gradients), optionally
recoloured per mesh (a tint multiplied in, and/or a hue/saturation/brightness change)."""
import bpy

## Light levels for shadow, mid and lit, and where the bands switch.
BANDS = [(0.0, 0.7), (0.25, 0.92), (0.6, 1.12)]
## Every colour gets a little livelier (the textures are muted for realistic games).
SATURATION = 1.2


def apply(meshes, colours, log):
    for mesh in meshes:
        recolour = _recolour_for(mesh.name, colours)
        for slot in mesh.material_slots:
            if slot.material is not None:
                slot.material = _toon_copy(slot.material, recolour)
    log("toon materials on", len(meshes), "meshes")


def _recolour_for(mesh_name, colours):
    for key, value in colours.items():
        if key in mesh_name:
            return value
    return None


def _toon_copy(source, recolour):
    material = bpy.data.materials.new(source.name + "_toon")
    material.use_nodes = True
    material.blend_method = source.blend_method if hasattr(source, "blend_method") else "OPAQUE"
    nodes = material.node_tree.nodes
    links = material.node_tree.links
    nodes.clear()
    colour = _base_colour(source, nodes)
    colour = _recoloured(nodes, links, colour, recolour or {})
    light = _banded_light(nodes, links)
    multiply = nodes.new("ShaderNodeMix")
    multiply.data_type = "RGBA"
    multiply.blend_type = "MULTIPLY"
    multiply.inputs["Factor"].default_value = 1.0
    links.new(colour, multiply.inputs[6])
    links.new(light, multiply.inputs[7])
    emission = nodes.new("ShaderNodeEmission")
    links.new(multiply.outputs[2], emission.inputs["Color"])
    output = nodes.new("ShaderNodeOutputMaterial")
    links.new(emission.outputs["Emission"], output.inputs["Surface"])
    return material


def _base_colour(source, nodes):
    """The source's base colour texture (copied into the new tree), or a flat colour."""
    image = None
    flat = (0.8, 0.8, 0.8, 1.0)
    if source.use_nodes:
        for node in source.node_tree.nodes:
            if node.type == "BSDF_PRINCIPLED":
                flat = tuple(node.inputs["Base Color"].default_value)
                image = _image_feeding(node.inputs["Base Color"])
    if image is None:
        rgb = nodes.new("ShaderNodeRGB")
        rgb.outputs[0].default_value = flat
        return rgb.outputs[0]
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    texture.interpolation = "Closest"
    return texture.outputs["Color"]


def _image_feeding(socket, depth=0):
    """The image texture somewhere upstream of a socket (glTF imports can put
    a vertex-colour mix between the texture and the material)."""
    if depth > 6:
        return None
    for link in socket.links:
        node = link.from_node
        if node.type == "TEX_IMAGE":
            return node.image
        for upstream in node.inputs:
            image = _image_feeding(upstream, depth + 1)
            if image is not None:
                return image
    return None


def _recoloured(nodes, links, colour, recolour):
    hue_shift, saturation, brightness = recolour.get("hue", [0.0, 1.0, 1.0])
    adjust = nodes.new("ShaderNodeHueSaturation")
    adjust.inputs["Hue"].default_value = 0.5 + hue_shift
    adjust.inputs["Saturation"].default_value = saturation * SATURATION
    adjust.inputs["Value"].default_value = brightness
    links.new(colour, adjust.inputs["Color"])
    if "tint" not in recolour:
        return adjust.outputs["Color"]
    tint = nodes.new("ShaderNodeMix")
    tint.data_type = "RGBA"
    tint.blend_type = "MULTIPLY"
    tint.inputs["Factor"].default_value = 1.0
    tint.inputs[7].default_value = (*recolour["tint"], 1.0)
    links.new(adjust.outputs["Color"], tint.inputs[6])
    return tint.outputs[2]


def _banded_light(nodes, links):
    """How lit the surface is, snapped to BANDS (EEVEE's Shader to RGB)."""
    diffuse = nodes.new("ShaderNodeBsdfDiffuse")
    to_rgb = nodes.new("ShaderNodeShaderToRGB")
    links.new(diffuse.outputs["BSDF"], to_rgb.inputs["Shader"])
    ramp = nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    elements = ramp.color_ramp.elements
    while len(elements) < len(BANDS):
        elements.new(0.5)
    for element, (position, level) in zip(elements, BANDS):
        element.position = position
        element.color = (level, level, level, 1.0)
    links.new(to_rgb.outputs["Color"], ramp.inputs["Fac"])
    return ramp.outputs["Color"]
