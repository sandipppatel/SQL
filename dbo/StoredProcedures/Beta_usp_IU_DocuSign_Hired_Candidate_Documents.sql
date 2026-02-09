CREATE PROCEDURE [Beta_usp_IU_DocuSign_Hired_Candidate_Documents]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 01/30/2019
-- Description	: Insert/update Hired Candidate documents
-- Parameters	: Exec [Beta_usp_IU_Hired_Candidate_Documents] 
-- =============================================
 @CandidateID INT=0
 ,@RequirementID INT=0
 ,@CompanyID TINYINT=0
 ,@DocumentATTACH Beta_ClientHiringDocumentAttachmentType READONLY
	
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
	
	DECLARE @EmploymentOATXNID INT
	DECLARE @CreatedOrModifiedBy INT=55 --auto generate user because auto import from docusign
	DECLARE @ContractTypeID INT;
	DECLARE @ClientID INT;

	SELECT @EmploymentOATXNID=eTxn.EmploymentOATXNID
			,@ClientID=RM.ClientID,
			@ContractTypeID=OAM.ContractTypeID 
		from Selection S WITH(NOLOCK)
		INNER JOIN MultipleSelection MS WITH(NOLOCK)
			ON MS.SelectionID=S.SelectionID
		INNER JOIN RequirementMaster RM WITH(NOLOCK)
			ON RM.RequirementID=S.RequirementID
		INNER JOIN OfferAcceptedTxn oTxn WITH(NOLOCK)
			ON oTxn.MultipleSelectionID=Ms.MultipleSelectionID
		INNER JOIN EmploymentOfferAcceptedTXN eTxn WITH(NOLOCK)
			ON eTxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
		Inner join OfferAcceptedMaster OAM WITH(NOLOCK)
			ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
		WHERE  S.CandidateID=@CandidateID 
			AND S.RequirementID=@RequirementID
			AND S.CompanyID=@CompanyID			

	IF (@EmploymentOATXNID<>0)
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
				,ModifiedBy
				,CompanyID
				)  
			SELECT @ClientID
				,@ContractTypeID
				,0
				,HiringDocumentName
				,HiringDocument
				,HiringDocumentLabel
				,DocumentExtension
				,DocumentType
				,NULL
				,@EmploymentOATXNID
				,@CreatedOrModifiedBy
				,@CreatedOrModifiedBy
				,@CompanyID
				FROM  @DocumentATTACH;
		END
     SELECT @EmploymentOATXNID
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

