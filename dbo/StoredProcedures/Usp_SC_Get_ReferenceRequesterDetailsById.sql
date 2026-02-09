
CREATE PROCEDURE [Usp_SC_Get_ReferenceRequesterDetailsById]
-- =============================================
-- Author:		Aravindhan
-- Create date:	19-Aug-2022
-- Description:	Account Manager detail by its id
-- Parameters:		Exec Usp_SC_Get_ReferenceRequesterDetailsById  @CandidateReferenceRequestID=4
-- =============================================
-- Add the parameters for the stored procedure here
@CandidateReferenceRequestID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 SELECT 
					UM.UserId AS RequesterId,										
					UM.DisplayUserName As RequesterName,					
					Um.UserEmail AS RequesterEmail,
					CM.ClientName AS RequesterCompanyName,
					CRR.RequirementID							
			FROM Usermaster UM  WITH (NOLOCK)
		    INNER JOIN CandidateReferenceRequest CRR ON CRR.RequestedBy = UM.UserID
			LEFT JOIN ClientUserTxn CUT ON CUT.Userid = UM.UserID
			LEFT JOIN Clientmaster CM ON CM.ClientId = CUT.ClientID
			WHERE CRR.CandidateReferenceRequestID = @CandidateReferenceRequestID                             
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

