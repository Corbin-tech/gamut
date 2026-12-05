import gamut/ui/skeleton
import gleeunit/should
import gleam/string
import lustre/attribute
import lustre/element

pub fn skeleton_renders_line_by_default_test() {
  let rendered =
    element.to_string(skeleton.skeleton(props: skeleton.props(), attrs: []))

  should.be_true(string.contains(rendered, "gamut-skeleton--line"))
  // Baked in: placeholders are decoration, never the announcement.
  should.be_true(string.contains(rendered, "aria-hidden=\"true\""))
}

pub fn skeleton_renders_shape_classes_test() {
  let circle =
    element.to_string(
      skeleton.skeleton(
        props: skeleton.Props(shape: skeleton.Circle),
        attrs: [],
      ),
    )
  should.be_true(string.contains(circle, "gamut-skeleton--circle"))

  let rect =
    element.to_string(
      skeleton.skeleton(
        props: skeleton.Props(shape: skeleton.Rect),
        attrs: [],
      ),
    )
  should.be_true(string.contains(rect, "gamut-skeleton--rect"))
}

pub fn skeleton_merges_user_classes_test() {
  let rendered =
    element.to_string(
      skeleton.skeleton(
        props: skeleton.props(),
        attrs: [attribute.class("title-line")],
      ),
    )

  should.be_true(string.contains(rendered, "gamut-skeleton--line title-line"))
}
