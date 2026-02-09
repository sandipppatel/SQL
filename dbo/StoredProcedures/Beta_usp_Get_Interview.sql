

CREATE PROCEDURE [Beta_usp_Get_Interview] 
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06-09-2017
-- Description	: Get interview Details
--Parameters	: Exec [Beta_usp_Get_Interview] 1,9895,10949151
-- =============================================
 @CompanyID TINYINT=0
 ,@InterviewID INT = 0
 ,@SelectionID INT=0
 
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	DECLARE @CandidateID  INT=0
		IF(@InterviewID <> 0)			
			BEGIN
				SELECT IM.InterviewID
					,IM.ClientHiringManagerID
					,ClientHiringManagerAddress=HiringManagerAddress.FullAddress
					,ClientHiringManagerContact=CHMM.Phone
					,ClientHiringManagerExt=CHMM.Extension
					,IM.InterviewAppeal
					,IM.InterviewType
					,InterviewDateTime=CONVERT(VARCHAR(10), im.InterviewDateTime, 101) +' ' + convert(VARCHAR(5),im.InterviewDateTime, 14)
					,IM.InterviewResultID
					,IM.InterviewComment
					,IDC.DressCode
					,INOT.Notes
					,FFC.CandidateFeedbackDescription
					,FFCL.ClientFeedbackDescription						
					,IRD.RefDocumentID
					,IRD.RefDocumentName								
					
					,IPT.PhoneNumber
					,IPT.PhoneTypeID
					
					,S.CandidateID
					,CM.Home
					,CM.Mobile
					,cm.Work

					,S.RequirementID
					,ActionID=MS.ActionTaken
					,S.SelectionID
					,RM.ClientID
					,ms.MultipleSelectionID
					,IsSurveyMail=CASE WHEN im.InterviewResultID = 3 THEN 0 ELSE 1 END
					,IsScheduleMail=CASE WHEN im.InterviewID = 0 THEN 1 ELSE 0 END
					,IsRejectedMail=CASE WHEN im.InterviewResultID = 4 THEN 0 ELSE 1 END
					,VideoLinks
					,IsCandidateCalling
					,ManagerPhone
				FROM [dbo].InterviewMaster IM WITH (NOLOCK)
					INNER JOIN InterviewTXN iTxn  WITH (NOLOCK) ON iTxn.InterviewID=im.InterviewID
					INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.MultipleSelectionID=iTxn.MultipleSelectionID
					INNER JOIN Selection S  WITH (NOLOCK) ON S.SelectionID=MS.SelectionID
					INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID
					INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
					
					LEFT OUTER JOIN [dbo].InterviewNotes INOT WITH (NOLOCK) ON IM.InterviewID = INOT.InterviewID
					LEFT OUTER JOIN [dbo].FeedbackFromCandidate FFC WITH (NOLOCK) ON IM.InterviewID = FFC.InterviewID
					LEFT OUTER JOIN [dbo].FeedbackFromClient FFCL WITH (NOLOCK) ON IM.InterviewID = FFCL.InterviewID
					LEFT OUTER JOIN [dbo].InterviewReferenceDocument IRD WITH (NOLOCK) ON IM.InterviewID = IRD.InterviewID
					LEFT OUTER JOIN [dbo].InterviewDressCode IDC WITH (NOLOCK) ON IM.InterviewID = IDC.InterviewID
					LEFT OUTER JOIN [dbo].InterviewLocation IL WITH (NOLOCK) ON IM.InterviewID = IL.InterviewID
					LEFT OUTER JOIN [dbo].InterviewPhoneTxn IPT WITH (NOLOCK) ON IM.InterviewID = IPT.InterviewID
					LEFT OUTER JOIN [dbo].PhoneTypeMaster PTM WITH (NOLOCK) ON IPT.PhoneTypeID = PTM.PhoneTypeID
					LEFT OUTER JOIN [dbo].ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = IM.ClientHiringManagerID
					LEFT OUTER JOIN [dbo].ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMCT.ClientHiringManagerID = CHMM.ClientHiringManagerID
					LEFT OUTER JOIN [dbo].Beta_vw_AddressDetail HiringManagerAddress WITH (NOLOCK) ON HiringManagerAddress.AddressID = CHMCT.AddressID					
				WHERE IM.InterviewID = @InterviewID
					AND IM.CompanyID=@CompanyID
				
				EXEC Beta_usp_GetAll_InterviewDetail @InterviewID ,@CompanyID
					
			END
		ELSE 
			BEGIN
				SELECT	S.CandidateID
					,S.RequirementID
					,S.SelectionID
					,RM.ClientID
					,CM.Home
					,CM.Mobile
					,cm.Work
					,IsSurveyMail=1
					,IsScheduleMail=1
					,IsRejectedMail=1
				FROM Selection S  WITH (NOLOCK) 
					INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID
					INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
					LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = CLM.ClientAccountTypeID
				WHERE S.SelectionID= @SelectionID
					AND S.CompanyID=@CompanyID
			END
			
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

