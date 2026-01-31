package main

import (
	"bufio"
	"fmt"
	"os"
	"runtime"
	"time"
)

const (
	width    = 1600
	height   = 1200
	maxIter  = 1000
	xMin     = -2.5
	xMax     = 1.0
	yMin     = -1.2
	yMax     = 1.2
)

func mandelbrot(cx, cy float64) int {
	var x, y float64 = 0, 0
	for i := 0; i < maxIter; i++ {
		x2 := x * x
		y2 := y * y
		if x2+y2 > 4.0 {
			return i
		}
		y = 2*x*y + cy
		x = x2 - y2 + cx
	}
	return maxIter
}

func colorFromIter(iter int) (r, g, b byte) {
	if iter == maxIter {
		return 0, 0, 0
	}
	// Simple gradient coloring
	t := float64(iter) / float64(maxIter)
	r = byte(9 * (1 - t) * t * t * t * 255)
	g = byte(15 * (1 - t) * (1 - t) * t * t * 255)
	b = byte(8.5 * (1 - t) * (1 - t) * (1 - t) * t * 255)
	return
}

func main() {
	start := time.Now()

	// Pre-calculate pixel data
	pixels := make([]byte, width*height*3)

	dx := (xMax - xMin) / float64(width)
	dy := (yMax - yMin) / float64(height)

	for py := 0; py < height; py++ {
		cy := yMin + float64(py)*dy
		for px := 0; px < width; px++ {
			cx := xMin + float64(px)*dx
			iter := mandelbrot(cx, cy)
			r, g, b := colorFromIter(iter)
			offset := (py*width + px) * 3
			pixels[offset] = r
			pixels[offset+1] = g
			pixels[offset+2] = b
		}
	}

	calcTime := time.Since(start)

	// Write PPM file
	file, err := os.Create("mandelbrot_go.ppm")
	if err != nil {
		fmt.Println("Error creating file:", err)
		return
	}
	defer file.Close()

	writer := bufio.NewWriter(file)
	fmt.Fprintf(writer, "P6\n%d %d\n255\n", width, height)
	writer.Write(pixels)
	writer.Flush()

	totalTime := time.Since(start)

	// Memory stats
	var m runtime.MemStats
	runtime.ReadMemStats(&m)

	fmt.Printf("Mandelbrot Set Generator (Go)\n")
	fmt.Printf("Image size: %d x %d\n", width, height)
	fmt.Printf("Max iterations: %d\n", maxIter)
	fmt.Printf("Calculation time: %v\n", calcTime)
	fmt.Printf("Total time (incl. file I/O): %v\n", totalTime)
	fmt.Printf("Memory allocated: %.2f MB\n", float64(m.Alloc)/1024/1024)
	fmt.Printf("Total allocated: %.2f MB\n", float64(m.TotalAlloc)/1024/1024)
	fmt.Printf("Output: mandelbrot_go.ppm\n")
}
