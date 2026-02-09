CREATE PROCEDURE [Beta_usp_Get_OffBoardingChecklistCandidate] 
-----------------------------------------------------------------------
--Author		: Sweta Rana
--Created On	: 18-7-2019
--Description	: Get All Offboard checklist details by candidate
--Parameters	: EXEC  [dbo].[Beta_usp_Get_OffBoardingChecklistCandidate] 1,1241120,23

--Update By : Sweta Rana
--Updated on : 6-12-2019
-- Desc : Added TerminationOfBenefits to select 
--------------------------------------------------------------------------------------------
 @CompanyID TINYINT=1
,@CandidateID INT = 0
,@ContractorTerminationRequestID INT=0

AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	--IF EXISTS(SELECT 1 FROM OffBoardingChecklistTxn WITH(NOLOCK) WHERE ContractorTerminationRequestID=@ContractorTerminationRequestID)

	--BEGIN

		SELECT OffBoardingChecklistTxnID 
			  --,OBCTxn.ContractorTerminationRequestID
			  ,IsExitInterview
			  ,IsLaptopCollected
			  ,IsCellphoneCollected
			  ,IsOtherItemsCollected
			  ,IsBatchIDCollected
			  ,IsSobCollected
			  ,IsBelongingCollected
			  ,IsKTDone
			  ,IsSystemAdminUpdated
			  ,IsMailboxAcessRevoked
			  ,IsRemoveFromWorkplace
			  ,IsRemoveFromWhatsapp
			  ,IsPasswordChanged
			  ,IsChecklistApproved
			  ,TerminationOfBenefits as TerminationOfBenefits
			  ,OBCTxn.CreatedDate
			  ,OBCTxn.CreatedBy
			  ,OBCTxn.ModifiedDate
			  ,OBCTxn.ModifiedBy
			  ,@ContractorTerminationRequestID as  ContractorTerminationRequestID
			  ,(CM.FirstName+' '+Cm.LastName) as CandidateName
			  ,CR.WorkOrder
			  ,CM.CandidateID
			  ,CM.CandidateID
			  ,CR.EmploymentOATXNID
			  ,RM.RequirementCode
			  ,c.ClientName
			  ,c.ClientID
		FROM  OffBoardingChecklistTxn OBCTxn WITH(NOLOCK)
		Right JOIN ContractorTerminationRequest CR WITH(NOLOCK) ON OBCTxn.ContractorTerminationRequestID=CR.ContractorTerminationRequestID
		Right JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON CR.EmploymentOATXNID=EOATxn.EmploymentOATXNID
		Right JOIN OfferAcceptedTXN  OATxn WITH(NOLOCK) ON EOATxn.OfferAcceptedTXNID=OATxn.OfferAcceptedTXNID
		Right JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=OATxn.MultipleSelectionID
		Right JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
		Right JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=S.CandidateID 
		Right JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
		Right JOIN ClientMaster C WITH(NOLOCK) ON RM.ClientID=C.ClientID
		WHERE  CM.CandidateID=@CandidateID AND CR.ContractorTerminationRequestID=@ContractorTerminationRequestID
		AND CR.CompanyID=@CompanyID

		--Attachment FOR Common
		SELECT OffBoardChecklistAttachmentID
		,OffBoardingChecklistTxnID
		,AttachmentName as [FileName]
		,AttachedDocument as FileContent
		,DocumentExtension as FileExtension
		,DocumentType as FileType
		,IsKT as IsKT
		,CreatedModifiedDate
		FROM OffBoardingChecklistAttachment WITH(NOLOCK) WHERE OffBoardingChecklistTxnID=(SELECT top 1 OffBoardingChecklistTxnID FROM OffBoardingChecklistTxn WITH(NOLOCK) WHERE ContractorTerminationRequestID=@ContractorTerminationRequestID)
		AND IsKT=0

		--Attachment FOR KT
		SELECT OffBoardChecklistAttachmentID
		,OffBoardingChecklistTxnID
		,AttachmentName as FileName
		,AttachedDocument as FileContent
		,DocumentExtension as FileExtension
		,DocumentType as FileType
		,IsKT as IsKT
		,CreatedModifiedDate
		FROM OffBoardingChecklistAttachment WITH(NOLOCK) WHERE OffBoardingChecklistTxnID=(SELECT TOP 1 OffBoardingChecklistTxnID FROM OffBoardingChecklistTxn WITH(NOLOCK) WHERE ContractorTerminationRequestID=@ContractorTerminationRequestID)
		AND IsKT=1


		SELECT CandidateOffBoardBelongingTxnID,
       OffBoardingChecklistTxnID,
       BelongingName as CandidateOffBoardBelongingText,
       CreatedDate
	   FROM CandiateOffBoardBeloging WITH(NOLOCK) WHERE OffBoardingChecklistTxnID=(SELECT top 1 OffBoardingChecklistTxnID FROM OffBoardingChecklistTxn WITH(NOLOCK) WHERE ContractorTerminationRequestID=@ContractorTerminationRequestID)
--END



	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

