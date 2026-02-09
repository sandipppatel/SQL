

CREATE PROCEDURE [Beta_usp_Delete_SkillGroupMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete SkillGroupMaster for individual 
	--Parameters	: Exec [Usp_Delete_SkillGroupMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@SkillGroupID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SkillGroupMaster WITH (NOLOCK)
				WHERE SkillGroupID = @SkillGroupID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM SkillGroupMaster
			WHERE SkillGroupID = @SkillGroupID AND CompanyID=@CompanyID

			SET @ID = @SkillGroupID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

