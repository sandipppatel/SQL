
CREATE PROCEDURE [dbo].[Beta_Usp_PowerAuto_PendingInterviewStatusCandidates] 
--=====================================================
--Author	    : Sunil Jadhav
--Created ON	: 23 May 2025
--Description	:Get Pending Interview Status Candidates after interview Date is parsed 
--Parameters	: EXECUTE [Beta_Usp_PowerAuto_PendingInterviewStatusCandidates] 27219, 1
--======================================================   
@InterviewID INT  = 0,
@CompanyID INT  = 1
AS
  	BEGIN TRY
  		BEGIN
  			SET NOCOUNT ON; 

			SELECT   
			  RM.ClientID,  
			  CM.ClientName,
			  S.RequirementID,  
			  RM.RequirementCode,  
			  S.CandidateId,   
			  CONCAT (CAM.FirstName ,' ',CAm.LastName ) CandidateName ,
					UM.UserEmail as Email, ------ Recruiter emailId
			  S.SelectionID,   
			  MS.MultipleSelectionID,  
			  CAST(MS.ActionTakenDate as date) as ActionTakenDate,   
			  CAST(IDtl.InterviewDateTime as DATE) as InterviewTakenDate,  
			  IM.InterviewDateTime   as InterviewDateTime,  
			  5 ActionTaken,   
			  IM.InterviewResultID, 
			  IRM.InterviewResultText,
			  Assesment.UserID as AssesmentByUserID,   
			  MS.UserID as ActionTakenByUserID,   
			  Sub.UserId as SubmissionByUserID, 
  				UM.DisplayUserName  AS SubmitedByUser,
			  IM.InterviewID,  
			  RM.JobTitleID,  
			  SS.ActionID,  
			  sm1.StatusName,  
			  sm1.StatusID,
			  RM.CompanyID
			  FROM MultipleSelection MS WITH (NOLOCK)  
			  INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID  
			  INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID  
			  INNER JOIN InterviewResultMaster IRM WITH (NOLOCK) ON IM.InterviewResultID = IRM.InterviewResultID 
			  INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = MS.SelectionID  
			  INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID = MS.SelectionID  
			  INNER JOIN (SELECT   
				  ID.InterviewDetailID,  
				  ID.InterviewID,  
				  ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID DESC) srno,  
				  InterviewDateTime 
				 FROM InterviewDetail ID WITH (NOLOCK)  
				 ) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1  
			  INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID  
			  LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1  
			  LEFT JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3  
			  LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
			  LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID 
			  INNER JOIN ClientMaster CM WITH(NOLOCK) ON  RM.ClientID=CM.ClientID
			  INNER JOIN CandidateMAster CAm   WITH (NOLOCK) ON CAM.CandidateID=S.CandidateID
			  LEFT JOIN dbo.UserMaster AS UM  WITH (NOLOCK) ON  UM.UserID = Sub.UserID
			 WHERE 
			  SS.ActionID >= 5  
			  AND MS.ActionTaken = 5  
			  AND SS.ActionID NOT IN(8, 9, 10)  
			  AND RM.ClientID <> 110 
			  AND IDtl.InterviewID =  @InterviewID
			  AND RM.CompanyID = @CompanyID
			 -- AND CAST (IM.InterviewDateTime AS DATE ) < CAST (GETDATE() AS DATE )
		 
	 
			

  			SET NOCOUNT OFF;
  
  		END
  	END TRY
  
  	BEGIN CATCH
  		EXEC uspErrorHandling
     END CATCH;

GO

