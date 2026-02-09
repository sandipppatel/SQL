
CREATE FUNCTION [dbo].[UDF_FindDistanceInMiles](@LatitudeSource AS       REAL,
                                           @LongitudeSource AS      REAL,
                                           @LatitudeDestination AS  REAL,
                                           @LongitudeDestination AS REAL)
RETURNS REAL
AS
     BEGIN
         DECLARE @dLat1InRad AS FLOAT(53);
         SET @dLat1InRad = @LatitudeSource * (PI() / 180.0);
         DECLARE @dLong1InRad AS FLOAT(53);
         SET @dLong1InRad = @LongitudeSource * (PI() / 180.0);
         DECLARE @dLat2InRad AS FLOAT(53);
         SET @dLat2InRad = @LatitudeDestination * (PI() / 180.0);
         DECLARE @dLong2InRad AS FLOAT(53);
         SET @dLong2InRad = @LongitudeDestination * (PI() / 180.0);
         DECLARE @dLongitude AS FLOAT(53);
         SET @dLongitude = @dLong2InRad - @dLong1InRad;
         DECLARE @dLatitude AS FLOAT(53);
         SET @dLatitude = @dLat2InRad - @dLat1InRad;

         /* Intermediate result a. */

         DECLARE @a AS FLOAT(53);
         SET @a = SQUARE(SIN(@dLatitude / 2.0)) + COS(@dLat1InRad) * COS(@dLat2InRad) * SQUARE(SIN(@dLongitude / 2.0));

         /* Intermediate result c (great circle distance in Radians). */

         DECLARE @c AS REAL;
         SET @c = 2.0 * ATN2(SQRT(@a), SQRT(1.0 - @a));
         DECLARE @kEarthRadius AS REAL;

         SET @kEarthRadius = 3956.0; --miles

         --SET @kEarthRadius = 6376.5;        

         /* kms */

         DECLARE @dDistance AS REAL;
         SET @dDistance = @kEarthRadius * @c;
         RETURN(@dDistance);
     END;

GO

