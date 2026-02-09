CREATE FUNCTION [dbo].[UDF_SC_TrimX](@str VARCHAR(MAX))
-- =============================================
-- Author:		Aravindhan
-- Create date: MAY 22 2021
-- Description:	Removes the spaces, white space, tabs, carriage returns, line feeds, etc
--              from the input string.
-- =============================================
 RETURNS VARCHAR(MAX)
AS
BEGIN
	RETURN dbo.UDF_SC_LeftTrimX(dbo.UDF_SC_RightTrimX(@str))
END

GO

