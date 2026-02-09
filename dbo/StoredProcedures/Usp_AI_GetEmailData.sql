CREATE PROCEDURE [Usp_AI_GetEmailData]
-- ==================================================================================
-- Author       : Kunal Adhikari
-- Create date	: 20-Sep-2022
-- Description	: Get Emails Data AI  
-- Parameters	: Exec [Usp_AI_GetEmailData] '',''
-- ==================================================================================
--DECLARE 
@Startdate DATETIME=NULL,
@Enddate DATETIME =NULL
--@Source varchar (25) =NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON; 
			 Select cm.CandidateID, concat(cm.firstname, ' ' ,cm.lastname) CandidateName,cm.email, b.* from [EmailSendReceiveTxn] a  WITH(NOLOCK)
				INNER JOIN  EmailReceiveFromSvcMaster b WITH(NOLOCK) on a.EmailReceiveFromSvcID = b.EmailReceiveFromSvcID
				INNER JOIN [EmailReceiveFromSvcCandidate] c WITH(NOLOCK) ON c.[EmailReceiveFromSvcID] = b.[EmailReceiveFromSvcID]
				INNER JOIN CandidateMaster cm WITH(NOLOCK) ON c.CandidateID = cm.CandidateID
				WHERE EmailReceiveDate between  CAST(@Startdate as date) and CAST(@Enddate as date)

             SET NOCOUNT OFF;

          END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

