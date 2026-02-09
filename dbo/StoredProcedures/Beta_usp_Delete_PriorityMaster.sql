

CREATE PROCEDURE [Beta_usp_Delete_PriorityMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete PriorityMaster for individual 
	--Parameters	: Exec [Usp_Delete_PriorityMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@PriorityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM PriorityMaster WITH (NOLOCK)
				WHERE PriorityID = @PriorityID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM PriorityMaster
			WHERE PriorityID = @PriorityID AND CompanyID=@CompanyID

			SET @ID = @PriorityID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

