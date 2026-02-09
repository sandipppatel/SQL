

CREATE PROCEDURE [Beta_usp_Delete_CheckListProcessMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 26-2-2019
	-- Description	: Delete Check List Process master for individual 
	--Parameters	: Exec [Beta_usp_Delete_CheckListProcessMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ProcessID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CheckListProcessMaster WITH (NOLOCK)
				WHERE ProcessID = @ProcessID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM CheckListProcessMaster
			WHERE ProcessID = @ProcessID AND CompanyID=@CompanyID

			SET @ID = @ProcessID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

