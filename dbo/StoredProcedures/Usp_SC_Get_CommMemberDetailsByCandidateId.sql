
CREATE PROCEDURE [Usp_SC_Get_CommMemberDetailsByCandidateId]
-- =============================================
-- Author:		Aravindhan
-- Created date:	10-May-2023
-- Description:	Community member basic detail by it candidateid
-- Parameters:		Exec Usp_SC_Get_CommMemberDetailsByCandidateId  @CandidateID=12617
-- =============================================

@CandidateID INT = 0,
@TalentChannelID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 Declare @CommunityMemberID INT = 0;
			 Set @CommunityMemberID = (Select CommunityMemberID from CandidateCommunityMappingTxn Where CandidateID = @CandidateID AND TalentChannelID = @TalentChannelID)

             SELECT 
					CMM.CommunityMemberID,
                    CMM.Email,  
					CMM.Password, 
					CCMTxn.CommunityClientID,
					CC.CommunityClientName,
				    CAV.IsVerify,
					CMP.FirstName,
					CMP.LastName 
             FROM CommunityMemberMaster CMM WITH (NOLOCK)   	
			 LEFT JOIN CommunityClientMemberTxn CCMTxn WITH (NOLOCK) ON CCMTxn.CommunityMemberID = CMM.CommunityMemberID
			 LEFT JOIN CommunityClient CC WITH (NOLOCK) ON CC.CommunityClientID = CCMTxn.CommunityClientID
			 LEFT JOIN CommunityAppVerification CAV ON CAV.CommunityMemberID = CMM.CommunityMemberID
			 LEFT JOIN CommunityMemberProfile CMP ON CMP.CommunityMemberID = CMM.CommunityMemberID
			 		        
             WHERE CMM.CommunityMemberID = @CommunityMemberID                   
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

