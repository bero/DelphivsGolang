program MandelbrotBenchmark;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.Diagnostics;

const
  Width = 1600;
  Height = 1200;
  MaxIter = 1000;
  XMin = -2.5;
  XMax = 1.0;
  YMin = -1.2;
  YMax = 1.2;

type
  TPixelArray = array of Byte;

function Mandelbrot(cx, cy: Double): Integer;
var
  x, y, x2, y2: Double;
  i: Integer;
begin
  x := 0;
  y := 0;
  for i := 0 to MaxIter - 1 do
  begin
    x2 := x * x;
    y2 := y * y;
    if x2 + y2 > 4.0 then
      Exit(i);
    y := 2 * x * y + cy;
    x := x2 - y2 + cx;
  end;
  Result := MaxIter;
end;

procedure ColorFromIter(iter: Integer; out r, g, b: Byte);
var
  t: Double;
begin
  if iter = MaxIter then
  begin
    r := 0;
    g := 0;
    b := 0;
    Exit;
  end;
  // Simple gradient coloring
  t := iter / MaxIter;
  r := Round(9 * (1 - t) * t * t * t * 255);
  g := Round(15 * (1 - t) * (1 - t) * t * t * 255);
  b := Round(8.5 * (1 - t) * (1 - t) * (1 - t) * t * 255);
end;

procedure WritePPM(const Filename: string; const Pixels: TPixelArray);
var
  Stream: TFileStream;
  Header: AnsiString;
begin
  Stream := TFileStream.Create(Filename, fmCreate);
  try
    Header := AnsiString(Format('P6'#10'%d %d'#10'255'#10, [Width, Height]));
    Stream.WriteBuffer(Header[1], Length(Header));
    Stream.WriteBuffer(Pixels[0], Length(Pixels));
  finally
    Stream.Free;
  end;
end;

var
  Pixels: TPixelArray;
  Stopwatch: TStopwatch;
  CalcTime, TotalTime: Int64;
  dx, dy, cx, cy: Double;
  px, py, iter, offset: Integer;
  r, g, b: Byte;

begin
  try
    Stopwatch := TStopwatch.StartNew;

    // Pre-calculate pixel data
    SetLength(Pixels, Width * Height * 3);

    dx := (XMax - XMin) / Width;
    dy := (YMax - YMin) / Height;

    for py := 0 to Height - 1 do
    begin
      cy := YMin + py * dy;
      for px := 0 to Width - 1 do
      begin
        cx := XMin + px * dx;
        iter := Mandelbrot(cx, cy);
        ColorFromIter(iter, r, g, b);
        offset := (py * Width + px) * 3;
        Pixels[offset] := r;
        Pixels[offset + 1] := g;
        Pixels[offset + 2] := b;
      end;
    end;

    CalcTime := Stopwatch.ElapsedMilliseconds;

    // Write PPM file
    WritePPM('mandelbrot_delphi.ppm', Pixels);

    TotalTime := Stopwatch.ElapsedMilliseconds;

    WriteLn('Mandelbrot Set Generator (Delphi)');
    WriteLn(Format('Image size: %d x %d', [Width, Height]));
    WriteLn(Format('Max iterations: %d', [MaxIter]));
    WriteLn(Format('Calculation time: %d ms', [CalcTime]));
    WriteLn(Format('Total time (incl. file I/O): %d ms', [TotalTime]));
    WriteLn(Format('Pixel array size: %.2f MB', [Length(Pixels) / 1024 / 1024]));
    WriteLn('Output: mandelbrot_delphi.ppm');

    WriteLn;
    WriteLn('Press Enter to exit...');
    ReadLn;
  except
    on E: Exception do
      WriteLn('Error: ', E.Message);
  end;
end.
