

CREATE PROCEDURE [Beta_usp_Delete_SkillTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete SkillTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_SkillTypeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@SkillTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SkillTypeMaster WITH (NOLOCK)
				WHERE SkillTypeID = @SkillTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM SkillTypeMaster
			WHERE SkillTypeID = @SkillTypeID AND CompanyID=@CompanyID

			SET @ID = @SkillTypeID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

