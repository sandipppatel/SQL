
CREATE PROCEDURE [Beta_usp_IU_Employment_FollowUp]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 08-05-2019
-- Description	: Insert or update EmploymentFollowUp for individual 
-- =============================================
@EmploymentFollowUpID INT = 0
,@EmploymentOATXNID INT = 0
,@FollowUpComment VARCHAR(MAX) = NULL
,@FollowUpCommentBy INT = 0	
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@EmploymentOATXNID <> 0
			AND @EmploymentOATXNID IS NOT NULL
			AND @FollowUpComment <> ''
			AND @FollowUpComment IS NOT NULL				
		)
		BEGIN
			IF (NOT EXISTS (SELECT 1 FROM EmploymentFollowUp WITH (NOLOCK)
						WHERE EmploymentFollowUpID = @EmploymentFollowUpID AND CompanyID=@CompanyID))
				BEGIN
					INSERT INTO [dbo].EmploymentFollowUp (
						EmploymentOATXNID
						,FollowUpComment
						,FollowUpCommentBy
						,FollowUpCommentedDate
						,CompanyID
						)
					VALUES (
						@EmploymentOATXNID
						,RTRIM(LTRIM(@FollowUpComment))
						,@FollowUpCommentBy
						,GETDATE()
						,@CompanyID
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
					WHERE EmploymentFollowUpID = @EmploymentFollowUpID AND CompanyID=@CompanyID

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

