CREATE FUNCTION [dbo].[UDF_GetFormattedCityStateFromZIPCodeID]
-- =============================================
-- Author:		Brett Wertz
-- Create date:	Oct 20, 2021
-- Description:	Get the Location for ZIPCodeID 
--  SELECT dbo.udf_GetFormattedCityStateFromZIPCodeID(5927, 0, 0) Returns: Somerset, NJ
--  SELECT dbo.udf_GetFormattedCityStateFromZIPCodeID(5927, 1, 0) Returns: Somerset, New Jersey
--  SELECT dbo.udf_GetFormattedCityStateFromZIPCodeID(5927, 1, 1) Returns: Somerset, New Jersey USA
--  SELECT dbo.udf_GetFormattedCityStateFromZIPCodeID(5927, 0, 1) Returns: Somerset, NJ USA
-- =============================================
(
-- Add the parameters for the function here
@ZIPCodeID		INT = 0,
@LongStateName	BIT = 0,
@IncludeCountry	BIT = 0
)
RETURNS VARCHAR(100)
AS
    BEGIN
        -- Declare the return variable here
        DECLARE @Location VARCHAR(100) = NULL;
		SELECT @Location = dbo.UDF_TrimX(
			CONCAT(
				CM.CityName, 
				', ', 
				CASE WHEN @LongStateName = 1 THEN SM.StateName ELSE SM.StateShortName END, 
				' ',
				CASE WHEN @IncludeCountry = 1 THEN COM.CountryShortName ELSE '' END
			))
		FROM ZIPCodeMaster ZIP WITH (NOLOCK)
		INNER JOIN CityMaster CM WITH (NOLOCK) ON ZIP.CityID = CM.CityID
		INNER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID = SM.StateID
		INNER JOIN CountryMaster COM WITH (NOLOCK) ON SM.CountryID = COM.CountryID
		WHERE ZIPCodeID = @ZIPCodeID

        -- Return the result of the function
        RETURN @Location;
    END;

GO

