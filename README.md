# Candy 2 Galaxy

A physics-based food merge game built with Godot. Drop matching foods into a pizza box, tilt them together, and see how big you can make them.

## How to play

Choose `Start Game` or press Enter or Space on the opening screen. Choose `Start training` to practice aiming, tilting, merging, and using a bomb. Level 1 starts when you finish. Choose `Skip training` or press Esc to go straight to Level 1.

Drop food into the pizza box. Two matching pieces merge when they touch. The food grows from candy to cookie, sushi, doughnut, waffle, burger, half pizza, whole pizza, party cake, and fruit tart. A half pizza can roll on its curved side or slide on its flat edge. The run ends if food stays above the dashed line for too long.

Candy and cookies are the first pieces you drop. Sushi, doughnuts, waffles, and burgers each gain a small chance of appearing once you make them. That chance rises with more drops. A burger is the largest piece you can drop. Half pizzas and larger pieces come from merges.

Each merge earns points based on the piece it creates. The timer starts on your first drop, and the game saves your best score on your device.

- Make a whole pizza in Level 1, a party cake in Level 2, and a fruit tart in Level 3. The numbers at the top show your progress. The first two goals advance the level automatically, and you keep the same board, score, time, and unused bombs.
- After making a fruit tart, choose `Continue challenge` or press Space to keep playing on the same board. Choose `End run` to return to the opening screen.
- The Level 3 result screen hints at a secret. Finding it clears the food from the box and opens a new drop sequence with its own ending. Your score and time carry over.
- Making a galaxy reveals the message “You deserve the whole galaxy.”
- You start with zero bombs and earn one every 1,000 points. Click the bomb icon or press `F` to use one. After a three-second scan, it clears about a quarter of the eligible pieces at random. In the food levels, pieces smaller than a whole pizza are eligible.

## Controls

- Move the mouse inside the box to aim and click to drop. You can also aim with the arrow keys and drop with Space. The piece in hand appears above the box.
- Press `Q` to tilt left or `E` to tilt right. Each successful drop gives you one tilt.
- Click `Help` or press `H` to pause and see the controls. Press `H` or Esc, or choose `Resume Game`, to continue.
- Background music starts on your first drop. The full box and galaxy endings each have their own music. Press `M` or click the sound button to toggle sound.
- Press `P` to open the restart prompt. Confirm to start at Level 1 or press Esc to keep playing.

## Run and export

Open `project.godot` in Godot 4.7 and press `F5` to run the game. To export a macOS build, create a `builds/` folder and use the included macOS export preset to generate `Candy 2 Galaxy.app`.
