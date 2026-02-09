
CREATE PROCEDURE[Usp_SC_IU_Comm_JobTitleMaster]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 24-Feb-2023
-- Description	: Insert or update Community JobTitleMaster for individual 
-- EXEC [Usp_SC_IU_Comm_JobTitleMaster] 0 ,'developer'
-- =============================================
@JobTitleID INT = 0 OUTPUT
,@JobTitleText VARCHAR(200) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@JobTitleText <> ''
				AND @JobTitleText IS NOT NULL
				)
		BEGIN
			----
			IF EXISTS(Select 1 from CommunityJobTitleMaster WITH (NOLOCK)
						WHERE CommunityJobTitleName = @JobTitleText ) 
					BEGIN
						Select @JobTitleID = CommunityJobTitleID --, 'Job Title is already existed!' as [Message] 
								from CommunityJobTitleMaster WITH (NOLOCK)
							WHERE CommunityJobTitleName = @JobTitleText 
						SET @ID = @JobTitleID
			END	
			ELSE
			BEGIN
					IF (NOT EXISTS (
								SELECT 1 
								FROM CommunityJobTitleMaster WITH (NOLOCK)
								WHERE CommunityJobTitleID = @JobTitleID
								)
							)
					BEGIN
				
						INSERT INTO [dbo].CommunityJobTitleMaster (CommunityJobTitleName)
						VALUES  (RTRIM(LTRIM(@JobTitleText)))

						SET @ID = IDENT_CURRENT('CommunityJobTitleMaster')
						SET @JobTitleID = @ID
					END
					ELSE
					BEGIN
						UPDATE [dbo].CommunityJobTitleMaster
						SET CommunityJobTitleName = (RTRIM(LTRIM(@JobTitleText)))
						WHERE CommunityJobTitleID = @JobTitleID

						SET @ID = @JobTitleID
					END
				END
		END
		--SELECT @ID
	END TRY

	BEGIN CATCH
	 select 0;
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

