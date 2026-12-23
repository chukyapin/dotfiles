-- Splits
rex.bind(";>l", "pane.split", { direction = "down" })
rex.bind(";>o", "pane.split", { direction = "right" })

-- Pane navigation
-- rex.bind("ctrl+h", "pane.select", { direction = "left" })
-- rex.bind("ctrl+j", "pane.select", { direction = "down" })
-- rex.bind("ctrl+k", "pane.select", { direction = "up" })
-- rex.bind("ctrl+l", "pane.select", { direction = "right" })
