
CREATE PROCEDURE [usp_GetAll_FieldGlassMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 18-01-2016
-- Description	: Get All Record of  FieldGlassMaster
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			select FieldglassID,FieldglassData from FieldGlassMaster where IsImport=0
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

