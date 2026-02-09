
CREATE PROCEDURE [Usp_AI_Get_CandidateEMailCommunication]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/9/2023
-- Description: Get Requirement Details based on Requirement ID
-- Parameters: Exec [Usp_AI_Get_CandidateEMailCommunication] @CandidateID
-- =============================================
--DECLARE
@CandidateID INT = NULL
AS
BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
            SELECT TOP 20 ETCT.CandidateID, ETC.RequirementID,
			ETC.UserID, ESRT.EmailSendRcvTxnDate,  ERFSM.EmailBody,
			ERFSTB.EmailReceiveFromTextBody FROM EmailToCandidate ETC WITH (NOLOCK)
			LEFT OUTER JOIN EmailToCandidateTxn ETCT WITH (NOLOCK) ON ETCT.EmailToCandidateID=Etc.EmailToCandidateID
			LEFT OUTER JOIN EmailSendReceivetxn ESRT WITH (NOLOCK) ON ESRT.EmailToCandidateTxnID=ETCT.EmailToCandidateTxnID
			LEFT OUTER JOIN EmailReceiveFromSvcMaster ERFSM WITH (NOLOCK) ON ERFSM.EmailReceiveFromSvcID=ESRT.EmailReceiveFromSvcID
			LEFT OUTER JOIN EmailReceiveFromSvcTextBody ERFSTB WITH (NOLOCK) ON ERFSTB.EmailReceiveFromSvcID=ERFSM.EmailReceiveFromSvcID
			WHERE ESRT.EmailToCandidateTxnID IS NOT Null AND ETCT.CandidateID = @CandidateID
			ORDER BY ESRT.EmailSendRcvTxnDate DESC   SET NOCOUNT OFF;
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

