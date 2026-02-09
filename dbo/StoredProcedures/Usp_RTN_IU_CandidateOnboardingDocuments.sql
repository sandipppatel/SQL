
CREATE PROCEDURE [Usp_RTN_IU_CandidateOnboardingDocuments]
-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 10/22/2019
-- Description	: Insert Candidate onboarded documents
-- Parameters	: Exec [Usp_RTN_IU_CandidateOnboardingDocuments]
-- =============================================
-----DECLARE
@CandidateID	INT=0,
@RequirementID	INT=0,
@HiringDocumentName     VARCHAR(300)   = NULL, --'MediaName -  test', 
@DocumentExtension VARCHAR(10)    = NULL,--'.pdf',
@DocumentType     VARCHAR(255)   = NULL, --'Application/pdf', --@MediaType
@HiringDocument  VARBINARY(MAX) = NULL --CAST(' ' as VARBINARY(max))--@MediaContent
AS
BEGIN
	BEGIN TRY
	DECLARE @CreatedBy INT  = (Select UserID FROM UserMaster WITH(NOLOCK) Where DisplayUserName = 'RTN')

	SET NOCOUNT ON;
	IF (@CandidateID > 0 and @HiringDocument is not null AND @RequirementID > 0 )
	   BEGIN
			 INSERT INTO [dbo].ClientHiringDocument(ClientID
				,ContractTypeID
				,IsDocumentVerified
				,HiringDocumentName
				,HiringDocument
				,HiringDocumentLabel
				,DocumentExtension
				,DocumentType
				,ClientDocumentOnContractID
				,EmploymentOATXNID
				,CreatedBy
				,CompanyID
				,IsFromCandidate
				)  
				SELECT RM.ClientID
				,OAm.ContractTypeID
				,0
				,@HiringDocumentName
				,@HiringDocument
				,@HiringDocumentName
				,@DocumentExtension
				,@DocumentType
				,NULL
				,EmploymentOATXNID
				,@CreatedBy
				,CM.CompanyID
				,1
			 FROM CandidateMaster CM WITH (NOLOCK) 
				 INNER JOIN Selection S WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
				 INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				 INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
				 INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				 INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
				 INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.selectionID = s.selectionID
													   AND SS.actionid = Ms.ActionTaken
				 LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			 WHERE Ms.ActionTaken = 7
				  AND SS.Actionid = 7
				  AND Cm.CandidateID = @CandidateID
				  AND OAM.HiringStatusID = 1
				  AND RM.RequirementID = @RequirementID

	   	   SELECT * FROM DBO.UDF_GetSPStatusAndMessage(1, 229);
		END

	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	   SELECT * FROM DBO.UDF_GetSPStatusAndMessage(0, 15);
	END CATCH;
END

GO

