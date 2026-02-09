


CREATE PROCEDURE [usp_Get_Interview] 
/*
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get Interview Master data 
Parameter	:	exec [usp_Get_Interview] 6136
					--Will provide you param soon   
IQueryable<InterviewMaster> pds = PersistSvr<InterviewMaster>.SearchBy(p => p.InterviewID == ID)
                .Include(ints => ints.InterviewNotes)
                .Include(il => il.InterviewLocations)
                .Include(fc => fc.FeedbackFromCandidates)
                .Include(fci => fci.FeedbackFromClients)
                .Include(rci => rci.InterviewReferenceDocuments)
                .Include(dc => dc.InterviewDressCodes)
                .Include(dc => dc.InterviewPhoneTxns.Select(s => s.PhoneTypeMaster))
                .Include(dc => dc.ClientHiringManagerMaster.ClientHiringManagerContactTxns.Select(d => d.AddressMaster.ZIPCodeMaster.CityMaster.StateMaster.CountryMaster)).DefaultIfEmpty();
*/
 @InterviewID INT = 0,
 @SelectionID INT=0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	DECLARE @CandidateID  INT=0
		IF(@InterviewID <> 0)			
			BEGIN
				SELECT IM.InterviewID,
						IM.InterviewAppeal,
						--im.InterviewDateTime,
						InterviewDateTime=CONVERT(VARCHAR(10), im.InterviewDateTime, 101) +' ' + convert(VARCHAR(5),im.InterviewDateTime, 14),
						IM.ClientHiringManagerID,
						IM.InterviewResultID,
						IM.InterviewType,
						IL.AddressID,						
						AM.ZIPCodeID,
						ZCM.ZIPCode,
						AM.Address1,
						SM.StateName,												
						IDC.DressCode,						
						INOT.Notes,
						IRD.RefDocumentID,
						IRD.RefDocumentName,
						--IRD.RefDocumentFile,
						--IRD.RefDocumentType,						
						FFC.CandidateFeedbackDescription,						
						FFCL.ClientFeedbackDescription,										
						IPT.PhoneNumber,
						IPT.PhoneTypeID,
						S.CandidateID,
						S.RequirementID,
						ActionID=MS.ActionTaken,
						S.SelectionID,
						RM.ClientID,
						ms.MultipleSelectionID,
						RM.RequirementCode,
						ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),CM.EMAIL) AS CandidateName,						
						CLM.ClientName,
						JT.JobTitleText,
						EmailTo = 'debra@rangam.com;Snehap@rangam.com;geetanjali@rangam.com'
						--submitResume.ResumeID,
						--submitResume.FileName as 'SubmitResume'
						,CAT.ClientAccountTypeID
				FROM [dbo].InterviewMaster IM WITH (NOLOCK)
					INNER JOIN InterviewTXN iTxn  WITH (NOLOCK) ON iTxn.InterviewID=im.InterviewID
					INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.MultipleSelectionID=iTxn.MultipleSelectionID
					INNER JOIN Selection S  WITH (NOLOCK) ON S.SelectionID=MS.SelectionID
					INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					INNER JOIN JobTitleMaster  JT WITH (NOLOCK) ON JT.JobTitleID=RM.JobTitleID
					INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
					INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
					
					--left join (select sr.ResumeID,sr.FileName,SelectionID from SubmissionMaster sm
					--		inner join SubmissionResume sr on sr.ResumeID=sm.ResumeID
					--		inner join SubmissionTXN stxn on stxn.SubmissionID=sm.SubmissionID
					--		inner join MultipleSelection ms on stxn.MultipleSelectionID=ms.MultipleSelectionID and ActionTaken=3) as submitResume
					--on submitResume.SelectionID=s.SelectionID 
					
					LEFT OUTER JOIN [dbo].InterviewNotes INOT WITH (NOLOCK) ON IM.InterviewID = INOT.InterviewID
					LEFT OUTER JOIN [dbo].FeedbackFromCandidate FFC WITH (NOLOCK) ON IM.InterviewID = FFC.InterviewID
					LEFT OUTER JOIN [dbo].FeedbackFromClient FFCL WITH (NOLOCK) ON IM.InterviewID = FFCL.InterviewID
					LEFT OUTER JOIN [dbo].InterviewReferenceDocument IRD WITH (NOLOCK) ON IM.InterviewID = IRD.InterviewID
					LEFT OUTER JOIN [dbo].InterviewDressCode IDC WITH (NOLOCK) ON IM.InterviewID = IDC.InterviewID
					LEFT OUTER JOIN [dbo].InterviewLocation IL WITH (NOLOCK) ON IM.InterviewID = IL.InterviewID
					LEFT OUTER JOIN [dbo].AddressMaster AM WITH (NOLOCK) ON AM.AddressID = IL.AddressID
					LEFT OUTER JOIN [dbo].ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
					LEFT OUTER JOIN [dbo].CityMASter CT WITH (NOLOCK) ON CT.CityID = ZCM.CityID
					LEFT OUTER JOIN [dbo].StateMASter SM WITH (NOLOCK) ON SM.StateID = CT.StateID	
					LEFT OUTER JOIN [dbo].InterviewPhoneTxn IPT WITH (NOLOCK) ON IM.InterviewID = IPT.InterviewID
					LEFT OUTER JOIN [dbo].PhoneTypeMaster PTM WITH (NOLOCK) ON IPT.PhoneTypeID = PTM.PhoneTypeID
					LEFT OUTER JOIN [dbo].ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = IM.ClientHiringManagerID
					LEFT OUTER JOIN [dbo].ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMCT.ClientHiringManagerID = CHMM.ClientHiringManagerID
					LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = CLM.ClientAccountTypeID
					--Client hiring manager master join is remaining
				WHERE IM.InterviewID = @InterviewID

				
				SELECT @CandidateID  =S.CandidateID FROM  Selection S  WITH (NOLOCK)
					INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.SelectionID=S.SelectionID
					INNER JOIN InterviewTXN iTxn  WITH (NOLOCK) ON iTxn.MultipleSelectionID=MS.MultipleSelectionID
					WHERE iTxn.InterviewID=@InterviewID

				exec usp_Get_CandidatePhone @CandidateID  

				exec usp_GetAll_InterviewDetail @InterviewID 
					
			END
		ELSE 
			BEGIN
				SELECT	S.CandidateID,
					S.RequirementID,
					S.SelectionID,
					RM.ClientID,
					CAT.ClientAccountTypeID
				FROM Selection S  WITH (NOLOCK) 
					INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
					LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = CLM.ClientAccountTypeID
				WHERE S.SelectionID= @SelectionID

				SELECT @CandidateID =S.CandidateID
					FROM Selection S  WITH (NOLOCK) 
						INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					WHERE S.SelectionID= @SelectionID

				exec usp_Get_CandidatePhone @CandidateID  
			END

			--BEGIN
			--	SELECT
			--		IRD.RefDocumentID,
			--			IRD.RefDocumentName,
			--			IRD.RefDocumentFile,
			--			IRD.RefDocumentType
			--	FROM [dbo].InterviewReferenceDocument IRD WITH (NOLOCK) 
			--	WHERE IRD.InterviewID = @InterviewID
			--END
			
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

