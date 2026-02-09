CREATE PROCEDURE [Beta_usp_Get_MarkettingMailCountPerUserRequirement]
-- =============================================
-- Author		: SWETA RANA
-- Create date	: 23/3/2020
-- Description	: GetMarketting mail count Peruser per requriment
--Parameters	: Exec [usp_Get_AppConfig] 1
-- =============================================
@UserID INT=0,
@RequirementID INT=0,
@CompanyID TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT COUNT(1)
             FROM EmailToCandidateTxn ETCX WITH (NOLOCK)
		   INNER JOIN EmailToCandidate ETC WITH (NOLOCK) ON ETCX.EmailToCandidateID=ETC.EmailToCandidateID
                  INNER JOIN UserMaster SenderU WITH (NOLOCK) ON SenderU.UserID = ETC.UserID
             WHERE ETC.UserID = @UserID
                   AND RequirementID = @RequirementID
                   AND ETC.EmailSentTypeID = 2
			    AND CAST(ETC.EmailSentDate AS DATE) =  CAST(GETDATE() as DATE)	
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

