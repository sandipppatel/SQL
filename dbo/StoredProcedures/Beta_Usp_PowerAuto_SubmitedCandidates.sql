
CREATE PROCEDURE [dbo].[Beta_Usp_PowerAuto_SubmitedCandidates] 
--=====================================================
--Author	    : Sunil Jadhav
--Created ON	: 23 May 2025
--Description	:Get Submited Candidates from last 2,3,5 days 
--Parameters	: EXCE [USP_Get_SubmitedCandidates]
--======================================================   
AS
  	BEGIN TRY
  		BEGIN
  			SET NOCOUNT ON; 

				SELECT  RM.ClientID,   
						CM.ClientName,
						S.RequirementID,  
						RM.RequirementCode,  
						UM.DisplayUserName  AS SubmitedByUser,
						S.CandidateId,   
						CONCAT (CAM.FirstName ,' ',CAm.LastName ) CandidateName ,
						CAM.Email,
						S.SelectionID, s.RequirementID  , UM.CompanyID ,SM.SubmissionStatus,AM.ActionName,MS.ActionTakenDate,MS.ActionTaken
					 FROM dbo.Selection S WITH (NOLOCK)  
					 INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID
					 INNER JOIN ClientMaster CM WITH(NOLOCK) ON  RM.ClientID=CM.ClientID
					 INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
					 INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
					 INNER JOIN ActionMaster AM WITH (NOLOCK) ON ss.ActionID=AM.ActionID
					 INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
					 INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
					 INNER JOIN dbo.UserMaster AS UM  WITH (NOLOCK) ON  UM.UserID = Ms.UserID  
					 INNER JOIN CandidateMAster CAm   WITH (NOLOCK) ON CAM.CandidateID=S.CandidateID
					 WHERE ss.ActionID = 3  	 
					  AND MS.ActionTaken=3
					  AND SM.SubmissionStatus = 2  
					  AND CAST (MS.ActionTakenDate AS DATE ) >= CAST(DATEADD(DAY, -4, GETDATE()) AS DATE)
	 
			

  			SET NOCOUNT OFF;
  
  		END
  	END TRY
  
  	BEGIN CATCH
  		EXEC uspErrorHandling
     END CATCH;

GO

