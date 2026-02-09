

CREATE PROCEDURE [Beta_usp_IU_SkillGroupMaster]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	-- Description	: Insert or update SkillGroupMaster for individual 
	/*Parameters	: Exec [Usp_IU_SkillGroupMaster] 1,N'Marketing'
*/
	-- =============================================
	@SkillGroupID INT = 0
	,@SkillGroupName VARCHAR(100) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@SkillGroupName <> ''
				AND @SkillGroupName IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SkillGroupMaster WITH (NOLOCK)
						WHERE SkillGroupID = @SkillGroupID
						)
					)
			BEGIN
				INSERT INTO [dbo].SkillGroupMaster (SkillGroupName,CompanyID )
				VALUES (@SkillGroupName,@CompanyID )

				SET @ID = IDENT_CURRENT('SkillGroupMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SkillGroupMaster
					SET SkillGroupName = @SkillGroupName
					,CompanyID=@CompanyID
				WHERE SkillGroupID = @SkillGroupID

				SET @ID = @SkillGroupID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

