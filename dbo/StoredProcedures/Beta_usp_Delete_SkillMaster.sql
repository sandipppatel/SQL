

CREATE PROCEDURE [Beta_usp_Delete_SkillMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete SkillMaster for individual 
	--Parameters	: Exec [Usp_Delete_SkillMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@SkillID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SkillMaster WITH (NOLOCK)
				WHERE SkillID = @SkillID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM SkillMaster
			WHERE SkillID = @SkillID AND CompanyID=@CompanyID

			SET @ID = @SkillID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

