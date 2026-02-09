

CREATE PROCEDURE [Beta_usp_IU_SkillLevelMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update SkillLevelMaster for individual 
/*
	Parameters	: Exec [Usp_IU_SkillLevelMaster] 1,N'Beginner'
*/
-- =============================================
	@SkillLevelID INT = 0
	,@SkillLevelName VARCHAR(100) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@SkillLevelName <> ''
				AND @SkillLevelName IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SkillLevelMaster WITH (NOLOCK)
						WHERE SkillLevelID = @SkillLevelID
						)
					)
				BEGIN
					INSERT INTO [dbo].SkillLevelMaster (SkillLevelName,CompanyID )
					VALUES (@SkillLevelName,@CompanyID )

					SET @ID = IDENT_CURRENT('SkillLevelMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].SkillLevelMaster
						SET SkillLevelName = @SkillLevelName
							,CompanyID=@CompanyID
					WHERE SkillLevelID = @SkillLevelID

					SET @ID = @SkillLevelID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

