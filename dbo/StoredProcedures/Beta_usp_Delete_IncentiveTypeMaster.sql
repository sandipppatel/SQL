


CREATE PROCEDURE [Beta_usp_Delete_IncentiveTypeMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09-09-2019
-- Description	: Delete IncentiveTypeMaster for individual 
--Parameters	: Exec [Usp_Delete_IncentiveTypeMaster] @IncentiveTypeID=111
--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
-- =============================================
@CompanyID tinyint=1
,@IncentiveTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IncentiveTypeMaster WITH (NOLOCK) 
				WHERE IncentiveTypeID = @IncentiveTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM IncentiveTypeMaster
			WHERE IncentiveTypeID = @IncentiveTypeID AND CompanyID=@CompanyID

			SET @ID = @IncentiveTypeID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

