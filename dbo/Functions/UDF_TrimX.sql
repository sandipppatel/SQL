CREATE FUNCTION [dbo].[UDF_TrimX]
-- =============================================
-- Author:		Brett Wertz
-- Create date: Jul 22 2021
-- Description:	Removes the spaces, white space, tabs, carriage returns, line feeds, etc
--              from the input string.
-- =============================================
(@str VARCHAR(MAX)) RETURNS VARCHAR(MAX)
AS
BEGIN
	RETURN dbo.UDF_LeftTrimX(dbo.UDF_RightTrimX(@str))
END

GO

