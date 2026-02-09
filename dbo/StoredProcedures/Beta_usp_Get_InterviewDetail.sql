
CREATE PROCEDURE [Beta_usp_Get_InterviewDetail]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06-12-2018
-- Description	: Get interview details log 
--Parameters	: Exec [Beta_usp_Get_InterviewDetail] 
	-- =============================================
 @InterviewDetailID INT =0
 ,@CompanyID TINYINT =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	
		SELECT IM.InterviewID
			,IM.InterviewDetailID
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
			,clm.ClientAccountTypeID
			,ms.MultipleSelectionID
			,IsSurveyMail=CASE WHEN im.InterviewResultID = 3 THEN 0 ELSE 1 END
			,IsScheduleMail=CASE WHEN im.InterviewID = 0 THEN 1 ELSE 0 END
			,IsRejectedMail=CASE WHEN im.InterviewResultID = 4 THEN 0 ELSE 1 END
			,VideoLinks
			,IsCandidateCalling
			,ManagerPhone
			, IM.GoogleMapsUrl as GoogleMapsURL
			, IM.PointOfContactUserID as PointOfContactUserID
			,IM.EnteranceFileName as EnterancePhotoName
			,IM.ClientFollowup
			,IM.CandidateThankYouNote
		FROM [dbo].InterviewDetail IM WITH (NOLOCK)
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
		WHERE IM.InterviewDetailID = @InterviewDetailID
			AND IM.CompanyID=@CompanyID
				
		DECLARE @InterviewID INT=0
		SELECT @InterviewID =InterviewID FROM InterviewDetail WITH(NOLOCK) 
			WHERE InterviewDetailID=@InterviewDetailID AND CompanyID=@CompanyID

		EXEC Beta_usp_GetAll_InterviewDetail @InterviewID ,@CompanyID
		
	
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

