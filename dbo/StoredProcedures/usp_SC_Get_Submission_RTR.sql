
CREATE PROCEDURE [usp_SC_Get_Submission_RTR]
	
--============================
--Author		: Haresh Kyada
--Created On	: 29 JUL 2022
--Description	: Get the CRA Information if candidate accepted or declined
--========================================
@SubmissionID INT=0,
@ClientID INT=0,
@CompanyID INT=0
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
            			 
			SELECT 
				RM.RequirementID
				,RM.RequirementCode
				,CM.ClientName
				,JTM.JobTitleText
				,Cand.FirstName
				,Cand.LastName
				,Cand.Email
				,BirthDate=CONVERT(VARCHAR(12),Cand.BirthDate,101)
				,craTxn.IsAccepted
				,craTxn.Comment
				,craTxn.CreatedDate
			FROM SubmissionMaster SM WITH(NOLOCK)
				INNER JOIN SubmissionTxn sTxn WITH(NOLOCK)
					ON sTxn.SubmissionID=SM.SubmissionID
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.MultipleSelectionID=sTxn.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK)
					ON S.SelectionID=MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=S.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON JTM.JobtitleID=RM.JobTitleID
				INNER JOIN CandidateMaster Cand WITH(NOLOCK)
					ON Cand.CandidateID=S.CandidateID
				INNER JOIN SubmissionCRATxn craTxn WITH(NOLOCK)
					ON craTxn.SubmissionID=SM.SubmissionID
				WHERE SM.SubmissionID=@SubmissionID
					AND RM.ClientID=@ClientID
					
            SET NOCOUNT OFF;
        END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;             
        END CATCH;
    END;

GO

