

CREATE PROCEDURE [Beta_usp_Delete_CheckListSubProcessMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 27-2-2019
	-- Description	: Delete Check List SubProcess master for individual 
	--Parameters	: Exec [Beta_usp_Delete_CheckListSubProcessMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@SubProcessID INT=0
	,@ProcessID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CheckListSubProcessMaster WITH (NOLOCK)
				WHERE SubProcessID=@SubProcessID AND ProcessID = @ProcessID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM CheckListSubProcessMaster
			WHERE SubProcessID=@SubProcessID AND ProcessID = @ProcessID AND CompanyID=@CompanyID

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

