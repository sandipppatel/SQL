
CREATE PROCEDURE [Usp_SC_Comm_Get_MemberConfiguration]
-- =============================================
-- Author:		Aravindhan
-- Create date: 09-03-2023
-- Description:	Get  Community Member config
-- EXEC Usp_SC_Comm_Get_MemberConfiguration 
-- =============================================
@CommunityMemberID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
       SELECT [CommunityMemberConfigurationID]
      ,[CommunityMemberID]
      ,[HideDeclinedEvents]
      ,[NotifyOnEventInvitation]
      ,[OpenForMentorship]
      ,[LookingForMentors]
      ,[ProfessionalGoals]
      ,[Hobbies]
      ,[HideFirstDayChecklist]
      ,[NotifyOnCommunityAnnouncements]
      ,[NotifyOnCommunityMessages]
      ,[NotifyOnCommunityCalendarReminders]
      ,[NotifyOnNewRequestRoles]
      ,[NotifyOnNewRequestHiring]
      ,[NotifyOnNewRequestEvent]
      ,[NotifyOnNewRequestCommunity]
      ,[NotifyOnHiringProcessSubmission]
      ,[NotifyOnHiringProcessInterview]
      ,[NotifyOnHiringProcessHired]
  FROM [dbo].[CommunityMemberConfiguration]
        where CommunityMemberID = @CommunityMemberID	
		
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

