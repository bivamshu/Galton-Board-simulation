# Galton board

A thousand balls fall through twelve rows of pegs and build a bell curve. Made with Godot 4.

![A finished run beside the binomial curve](docs/board.png)

Each ball is a physics body, and nothing tells it where to land. The board counts where it does, and compares the average and spread with the binomial distribution.

## Run it

Open `project.godot` in Godot 4.2 or later and press Play.

| Key | |
| --- | --- |
| Space | Pause or pour |
| Up, Down | Faster or slower |
| R | Start again |

## How close is it?

The binomial distribution assumes each peg is a fair coin toss, independent of the last. Real bounces aren't quite: a very bouncy ball skips pegs and lands too far out, and a dull one follows the ball before it. The bounce here was tuned until the spread matched the theory (1.73 bins), so the match in spread is by design. The bell shape isn't.

`tests/distribution.gd` drops all the balls without a window and checks the result:

```
godot --headless --fixed-fps 60 --path . -s tests/distribution.gd
```
