CREATE PROCEDURE [Usp_IU_SkillGroupMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Insert or update SkillGroupMaster for individual 
	/*Parameters	: Exec [Usp_IU_SkillGroupMaster] 1,N'Marketing'
*/
	-- =============================================
	@SkillGroupID INT = 0
	,@SkillGroupName VARCHAR(100) = NULL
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
				INSERT INTO [dbo].SkillGroupMaster (SkillGroupName)
				VALUES (@SkillGroupName)

				SET @ID = IDENT_CURRENT('SkillGroupMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SkillGroupMaster
				SET SkillGroupName = @SkillGroupName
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

