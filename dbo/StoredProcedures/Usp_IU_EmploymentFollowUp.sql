CREATE PROCEDURE [Usp_IU_EmploymentFollowUp]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 25-Jan-16
-- Description	: Insert or update EmploymentFollowUp for individual 
/*	
	Parameters	: Exec [Usp_IU_EmploymentFollowUp] 
*/
-- =============================================
	@EmploymentFollowUpID INT = 0
	,@EmploymentOATXNID INT = 0
	,@FollowUpComment VARCHAR(max) = NULL
	,@FollowUpCommentBy INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@EmploymentOATXNID <> 0
				AND @EmploymentOATXNID IS NOT NULL
				AND @FollowUpComment <> ''
				AND @FollowUpComment IS NOT NULL				
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM EmploymentFollowUp WITH (NOLOCK)
						WHERE EmploymentFollowUpID = @EmploymentFollowUpID
						)
					)
			BEGIN
				INSERT INTO [dbo].EmploymentFollowUp (
					EmploymentOATXNID
					,FollowUpComment
					,FollowUpCommentBy
					,FollowUpCommentedDate
					)
				VALUES (
					@EmploymentOATXNID
					,RTRIM(LTRIM(@FollowUpComment))
					,@FollowUpCommentBy
					,GETDATE()
					)

				SET @ID = IDENT_CURRENT('EmploymentFollowUp')
			END
			ELSE
			BEGIN
				UPDATE [dbo].EmploymentFollowUp
				SET EmploymentOATXNID = @EmploymentOATXNID
					,FollowUpComment = RTRIM(LTRIM(@FollowUpComment))
					,FollowUpCommentBy = @FollowUpCommentBy
					,FollowUpCommentedDate = GETDATE()
				WHERE EmploymentFollowUpID = @EmploymentFollowUpID

				SET @ID = @EmploymentFollowUpID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

