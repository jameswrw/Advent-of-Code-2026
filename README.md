# Advent of Code 2026
### Solutions in Swift for the 2026 edition of Advent of Code.

The aim is to provide working solutions for the 2026 edition of Advent of Code. I'm not trying to solve them the instant they are released, and I'm not looking for the most elegant soloution. If my first working solution to a puzzle is a brute force monster that's what I'm posting - as long as it completes in a reasonable time limit.

* 1a: Put the ids in a dictionary. Dictionary keys are the ids and dictionary values are the frequency of each id. Sort the dictionary by increasing value. Take the last three values and summate.
* 1b: Exactly the same but take the first three values after ordering.
* 2a: Make a map of colours to value: r->0, o->1, y->2 etc. Walk thhrough the program adding the delta between each step with the proviso that if the delta is zero (i.e. adhacent colours are the same) then add six instead.
* 2b: Same but first sort the program by value with the proviso that we treat first value (red) as six rather than zero. Then pass the sorted program to the same routine as for 2a.
* 3a: Start in the top left and work your way aong each row and down each column in turn. If you find a # look for more #s in the row. Store the candiate lengths (delta between the initial # and subsequent ones in the row). For each candiate see if there is a # length below, and length below and length along too. If so you've found a square. Increment the square count, and output it once the entire forest is searched.
* 3b: Same except you look for any #s to the right and to the right and below of the initial #. That gives you a vector (x, y) to the next #. If there are trees at (-y, x) and (x-y, x+y) as well you have a square.
* 4a: I brute forced this one - it takes ~10s on an M1 Max in debug. 
	1. Find unique colours in barcode - so rg??bb becomes rgb. 
	2. Try permutations of it. 
	3. If that fails add all single permuations of the unique colours - rgbr, rgbg, rgbb. 
	4. Try permutations of those. 
	5. Go to 3 until something works
* 4b: Permuations don't work here! 
	1. 	Use a smarter solution inspired by Enigma cribs. 
	2. Chunk up barcode into chunks of length n and compare with the first n characters of the mega barcode.
	3. For chunk length one, since the first colour is a wildcard ('?'), it will match anything, so we really should keep track of what it (and any other wild card matches) and make sure any particular wild card always matches the same instruction. However, from inspection it is obvious that chunk length one does not work as there is more than one colour in the barcode. 
	4. The first non wildcard in the input is the second character - it's a 'b'. Starting with a chunk size of two means either we're unlucky and every other character is a 'b' and we get false positives, or this very simple crib match is good enough. 
	5. Further inspection shows we're lucky. The existence of, for example, 'bry' is enough to demonstrate this. Start at chunk size two and increase until we find a chunk that covers the whole barcode. Finds the solution in an instant.
* 5a: The permuations from above come in useful here. 
	1. Get every single, double and triple permuation of the buttons.
	2. Parse the buttons and calculate the microwave display. I used regex to parse the buttons as I'm masochistic like that.
	3. Sum up all the distinct display values.
* 5b: Took a bit of thought on how to attack this one, but it turns out to be fairly straitghtforward. Not the fastest implementation takes 20-30 seconds.
	1. Create a set of obtainable values seeded with 0
	2. For each value in the set apply each button
	3. Add the results to the set
	4. Repeat until the set stops growing - this means every button generates a previously generated value, so you're not going to see anything new from now on.
	5. Sum up all the values in the set.
* 6a: Parse input into a set of nodes and assemble into a grid. Arbitarily put the smalles corner id in the top right for reproducibility, and return the centre light id.
* 6b: Easy enough once the rotation function actually rotates rather than transposes 🙈. Try the various rotations and flips. When one of them matches the positions of lights 1,2, and 3 return the coordinates of light 2026.
* 7a: Simple enough just apply the instructions recursively. Start at trying to resolve SHOVEL and let it roll.
* 7b: Not so simple. You end up needing to solve simultaneous equations because you have locations that aren't trivially resolvable like in 7a. The solution rephrases the instructions as equations, then sets about solving them, and if/when it finds X it reports the coordinates. I asked AI how to go about solving the equations, and let it do it's thing. The realistic alternative is go use Z3, which I find equally unsatisfactory. Not my favourite type of puzzle.
* 8a: Easy - just turn the crank, expand the seed, and when it's large enough extract the password.
* 8b: Not easy. There's not enough memory to hold the expanded key, and the iterations required to get there you don't have time to reach a recursive solution.
 