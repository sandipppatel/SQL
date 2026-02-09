CREATE FUNCTION [dbo].[sptvalues]()
--=============================================
--Author		: SANDIP PATEL 
--Create date	: 06-10-2021
--Description	: Get Number from 0 to 1000
--Parameters	: Select * from [dbo].[sptvalues]()
--=============================================
RETURNS @tblvalues TABLE (number int)
AS
BEGIN
DECLARE @min int = 0	

	While @min <= 1000
	BEGIN
		INSERT INTO @tblvalues select @min	
		SET @min = @min + 1
	END
	RETURN ;
END

GO

