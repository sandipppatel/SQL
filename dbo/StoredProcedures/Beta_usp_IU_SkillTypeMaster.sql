

CREATE PROCEDURE [Beta_usp_IU_SkillTypeMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update SkillTypeMaster for individual 
/*	
	Parameters	: Exec [Usp_IU_SkillTypeMaster] 
*/
-- =============================================
	@SkillTypeID INT = 0
	,@SkillTypeText VARCHAR(100) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@SkillTypeText <> ''
				AND @SkillTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SkillTypeMaster WITH (NOLOCK)
						WHERE SkillTypeID = @SkillTypeID
						)
					)
				BEGIN
					INSERT INTO [dbo].SkillTypeMaster (SkillTypeText,CompanyID )
					VALUES (@SkillTypeText,@CompanyID)

					SET @ID = IDENT_CURRENT('SkillTypeMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].SkillTypeMaster
							SET SkillTypeText = @SkillTypeText
								,CompanyID=@CompanyID
					WHERE SkillTypeID = @SkillTypeID

					SET @ID = @SkillTypeID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

