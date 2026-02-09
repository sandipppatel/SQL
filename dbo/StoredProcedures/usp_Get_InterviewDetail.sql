



CREATE PROCEDURE [usp_Get_InterviewDetail]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 22-03-2016
-- Description	: Get Single Record of Interview Detail
-- Parameters	: Exec [usp_Get_InterviewDetail] 21
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmploymentProjectStatusMaster Table
 @InterviewDetailID int =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		 
	  			Select  I.InterviewDetailID,
						I.InterviewID,
						I.InterviewAppeal,
						InterviewDateTime=CONVERT(VARCHAR(10), im.InterviewDateTime, 101) +' ' + convert(VARCHAR(5),im.InterviewDateTime, 14),
						I.ClientHiringManagerID,
						I.InterviewResultID,
						I.InterviewType,
						I.AddressID,						
						AM.ZIPCodeID,
						ZCM.ZIPCode,
						AM.Address1,
						SM.StateName,												
						I.DressCode,						
						I.Notes,
						I.RefDocumentName,
						I.CandidateFeedbackDescription,						
						I.ClientFeedbackDescription,										
						I.PhoneNumber,
						I.PhoneTypeID,
						S.CandidateID,
						S.RequirementID,
						ActionID=MS.ActionTaken,
						S.SelectionID,
						RM.ClientID,
						CAT.ClientAccountTypeID
					FROM InterviewDetail I WITH(NOLOCK)						
						LEFT JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = I.AddressID
						left JOIN PhoneTypeMaster PTM 	WITH(NOLOCK) ON PTM.PhoneTypeID = I.PhoneTypeID
						left JOIN InterviewResultMaster IRM WITH(NOLOCK) ON IRM.InterviewResultID = I.InterviewResultID
						left JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = I.ClientHiringManagerID 
						inner join InterviewMaster IM WITH (NOLOCK) on im.InterviewID=I.InterviewID
						INNER JOIN InterviewTXN iTxn  WITH (NOLOCK) ON iTxn.InterviewID=im.InterviewID
						INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.MultipleSelectionID=iTxn.MultipleSelectionID
						INNER JOIN Selection S  WITH (NOLOCK) ON S.SelectionID=MS.SelectionID
						INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
						LEFT OUTER JOIN [dbo].ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
						LEFT OUTER JOIN [dbo].CityMASter CT WITH (NOLOCK) ON CT.CityID = ZCM.CityID
						LEFT OUTER JOIN [dbo].StateMASter SM WITH (NOLOCK) ON SM.StateID = CT.StateID
						INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
						LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = CLM.ClientAccountTypeID	
					WHERE 	I.InterviewDetailID = @InterviewDetailID						


					declare @CandidateID int=0
					declare @InterviewID int=0
					SELECT @CandidateID  =S.CandidateID,@InterviewID=im.InterviewID
						from InterviewDetail I WITH(NOLOCK)						
							inner join InterviewMaster IM WITH (NOLOCK) on im.InterviewID=I.InterviewID
							INNER JOIN InterviewTXN iTxn  WITH (NOLOCK) ON iTxn.InterviewID=im.InterviewID
							INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.MultipleSelectionID=iTxn.MultipleSelectionID
							INNER JOIN Selection S  WITH (NOLOCK) ON S.SelectionID=MS.SelectionID
						
					WHERE I.InterviewDetailID=@InterviewDetailID

				exec usp_Get_CandidatePhone @CandidateID 

				exec usp_GetAll_InterviewDetail @InterviewID 

		 
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

