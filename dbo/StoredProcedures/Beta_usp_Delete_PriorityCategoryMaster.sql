
CREATE PROCEDURE [Beta_usp_Delete_PriorityCategoryMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 03/12/2021	
	-- =============================================
	@CompanyID tinyint=1
	,@PriorityCategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM PriorityCategoryMaster WITH(NOLOCK)
				WHERE PriorityCategoryID = @PriorityCategoryID
					AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM PriorityCategoryMaster
			WHERE PriorityCategoryID = @PriorityCategoryID AND CompanyID=@CompanyID
			SET @ID = @PriorityCategoryID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

