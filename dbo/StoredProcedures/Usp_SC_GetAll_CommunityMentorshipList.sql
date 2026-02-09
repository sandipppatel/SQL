
CREATE PROCEDURE [Usp_SC_GetAll_CommunityMentorshipList]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date: 28-03-2023
-- Description:	Get All Community mentorshiplist
-- EXEC Usp_SC_GetAll_CommunityMentorshipList  9598,1297
-- =============================================
@userid AS INT = 0,
@CommunityGroupID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
	  select 
	     D.MentorId MentorId, 
		  P.FirstName+' '+P.LastName Mentor,
		   Mentee = (  SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(P.FirstName +' '+P.LastName))
                          						    from CommunityRequest RQ
                               inner join CommunityRequestDetail RD with (nolock) 
                          	      on RQ.CommunityRequestID =RD.CommunityRequestID
                          	   inner join CommunityMemberProfile P with(nolock) 
                          		  on RQ.RequestedBy= P.CommunityMemberID 
                               where R.RequestedBy = RQ.RequestedBy
                          	      and RQ.CommunityRequestTypeID = 2 
                          		  and RQ.CommunityGroupID = @CommunityGroupID 
                          		  and RQ.IsApprove = 1
							  FOR XML PATH('')), 1, 1, ''))
	     from CommunityRequest R 
    inner join CommunityRequestDetail D with (nolock)
	     on R.CommunityRequestID =D.CommunityRequestID
	inner join CommunityMemberProfile P with(nolock) 
		 on D.MentorId  = P.CommunityMemberID 
    where R.RequestedBy = @userid 
		 and R.CommunityRequestTypeID = 2 
		 and R.CommunityGroupID = @CommunityGroupID 
		 and R.IsApprove = 1 
	 union
	 select 
	      R.RequestedBy Mentor,
		   P.FirstName+' '+P.LastName Name,
		      Mentee= ( SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(P.FirstName+' '+P.LastName))		   
	                           from CommunityRequest RQ 
                          inner join CommunityRequestDetail RD with (nolock) 
	                           on RQ.CommunityRequestID =D.CommunityRequestID
	                      inner join CommunityMemberProfile P with(nolock) 
	                     	  on D.MentorId = P.CommunityMemberID 
                          where RQ.CommunityRequestTypeID = 3 and RD.MentorId =D.MentorId  
	                     	  and RQ.CommunityGroupID = @CommunityGroupID 
	                     	  and RQ.IsApprove = 1 
				          FOR XML PATH('')), 1, 1, ''))
	      from CommunityRequest R 
     inner join CommunityRequestDetail D with (nolock) 
	      on R.CommunityRequestID =D.CommunityRequestID
	 inner join CommunityMemberProfile P with(nolock) 
		  on R.RequestedBy = P.CommunityMemberID 
    where D.MentorId = @userid 
	      and R.CommunityRequestTypeID = 3 
		  and R.CommunityGroupID = @CommunityGroupID 
		  and R.IsApprove = 1 
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

