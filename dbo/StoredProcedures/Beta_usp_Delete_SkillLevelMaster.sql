

CREATE PROCEDURE [Beta_usp_Delete_SkillLevelMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete SkillLevelMaster for individual 
	--Parameters	: Exec [Usp_Delete_SkillLevelMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@SkillLevelID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SkillLevelMaster WITH (NOLOCK)
				WHERE SkillLevelID = @SkillLevelID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM SkillLevelMaster
			WHERE SkillLevelID = @SkillLevelID AND CompanyID=@CompanyID

			SET @ID = @SkillLevelID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

