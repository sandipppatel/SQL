
CREATE PROCEDURE [Usp_SC_Comm_IU_OpenForMentorship] 
-- =============================================
-- Author:		Aravindhan
-- Create date: 13-Mar-2023
-- Description:	To add/ update MentorshipToggle
-- =============================================
-- Add the parameters for the stored procedure here
@CommunityMemberID			    INT	= 0
,@OpenForMentorship			    BIT	= NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
	Declare @ID INT = 0;
	IF ( @CommunityMemberID > 0)
	  BEGIN
		IF NOT EXISTS 
		( 
			SELECT 1
			FROM  [dbo].[CommunityMemberConfiguration]
			WHERE [CommunityMemberID] = @CommunityMemberID 
		)
		BEGIN
					
					INSERT INTO [dbo].[CommunityMemberConfiguration]                  
            ([CommunityMemberID]
			,[OpenForMentorship]
			--,[LookingForMentors]
           ,[HideFirstDayChecklist]           
           ,[NotifyOnCommunityMessages]
           ,[NotifyOnCommunityCalendarReminders]
           ,[NotifyOnNewRequestRoles]
           ,[NotifyOnNewRequestHiring]
           ,[NotifyOnNewRequestEvent]
           ,[NotifyOnNewRequestCommunity]
           ,[NotifyOnHiringProcessSubmission]
           ,[NotifyOnHiringProcessInterview]
           ,[NotifyOnHiringProcessHired])
		    VALUES
           (
			@CommunityMemberID		          
           ,@OpenForMentorship
           --,@LookingForMentors
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   )
		   SET @ID = IDENT_CURRENT('CommunityMemberConfiguration')
		
					
			
		END

		ELSE 

		BEGIN
					
					UPDATE [dbo].[CommunityMemberConfiguration]
					SET 
					   [OpenForMentorship] = ISNULL(@OpenForMentorship,[openForMentorship])
					   --,[LookingForMentors] = ISNULL(@LookingForMentors,[lookingForMentors])
					WHERE [CommunityMemberID] = @CommunityMemberID
					SET @ID = 1
					
			 
		END 
	  END
			
		

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;
        SELECT *
        FROM UDF_GetSPStatusAndMessage(0, 207);
	END CATCH
  SELECT @ID;
	SET NOCOUNT OFF; 
END

GO

