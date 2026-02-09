
CREATE PROCEDURE [Usp_SC_Get_MessagesByCandidateID]
-- =============================================
-- Author:		Aravindhan R
-- Create date: 16-May-2022
-- Description: Get Email To Candidate By CandidateID
-- EXEC Usp_SC_Get_MessagesByCandidateID 110,5158,'tes'
-- ============================================= 

@ClientID AS INT = 0,
@CandidateID AS INT = 0,
@Keywords varchar(Max) = ''
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT ETC.EmailToCandidateID
			  ,ETCT.CandidateID
			  ,ETC.EmailBody			 
			  ,ETC.EmailSentDate
			  ,FEM.UserName AS FromUserName
			  ,FEM.Email As FromUserEmail
		FROM [dbo].[EmailToCandidate] ETC WITH (NOLOCK) 
		INNER JOIN EmailToCandidateTxn ETCT WITH (NOLOCK) ON ETCT.EmailToCandidateID = ETC.EmailToCandidateID
		INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.FromEmailID = ETC.FromEmailID
		INNER JOIN ClientUserTxn CUT WITH (NOLOCK) ON CUT.UserID =  ETC.UserID		
		WHERE  CUT.ClientID = @ClientID AND ETCT.CandidateID = @CandidateID AND ETC.EmailBody like '%'+@Keywords+'%'

	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

