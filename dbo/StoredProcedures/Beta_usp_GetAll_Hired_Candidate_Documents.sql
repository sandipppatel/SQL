
CREATE PROCEDURE [Beta_usp_GetAll_Hired_Candidate_Documents] 
--Author	 : Haresh Kyada
--Updated ON.: 01/31/2019
--Description:	Candidate hiring document Details
--Parameter	 :	Exec [Beta_usp_GetAll_Hired_Candidate_Documents] 3084,1
@EmploymentOATXNID INT = 0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		DECLARE @DocCount INT=0
		SELECT @DocCount=COUNT(0) FROM ClientHiringDocument CHM WITH(NOLOCK) 
			WHERE CHM.EmploymentOATXNID=@EmploymentOATXNID AND CHM.CompanyID=@CompanyID

		IF(@DocCount=0)
			BEGIN
				--'Select current hired client ID'
				DECLARE @CurrentHiredClientID INT=0,@ContractTypeID INT=0
				SELECT @CurrentHiredClientID=RM.ClientID,@ContractTypeID=OAM.ContractTypeID
					FROM EmploymentOfferAcceptedTXN EM WITH(NOLOCK)			
						INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK)	
							ON Otxn.OfferAcceptedTXNID=em.OfferAcceptedTXNID
						INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)	
							ON OAM.OfferAcceptedID=Otxn.OfferAcceptedID
						INNER JOIN MultipleSelection MS WITH(NOLOCK)
							ON MS.MultipleSelectionID=Otxn.MultipleSelectionID
						INNER JOIN Selection S WITH(NOLOCK)
							ON S.SelectionID=MS.SelectionID
						INNER JOIN RequirementMaster RM WITH(NOLOCK)
							ON RM.RequirementID=S.RequirementID
						WHERE EM.EmploymentOATXNID = @EmploymentOATXNID AND EM.CompanyID=@CompanyID
					--end of get client ID

					--select previous Hired document counts and clientID
				DECLARE @PreviousHiredClientID INT=0,@PreviousHiredEmploymentOATXNID INT=0
				IF (@ContractTypeID>0)
					BEGIN
						SELECT TOP 1 @PreviousHiredEmploymentOATXNID=em.EmploymentOATXNID,@PreviousHiredClientID=RM.ClientID
							FROM EmploymentOfferAcceptedTXN EM WITH(NOLOCK)
								LEFT JOIN ClientHiringDocument chm WITH(NOLOCK)		
									ON CHM.EmploymentOATXNID=EM.EmploymentOATXNID
								INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK)	
									ON Otxn.OfferAcceptedTXNID=em.OfferAcceptedTXNID
								INNER JOIN MultipleSelection MS WITH(NOLOCK)
									ON MS.MultipleSelectionID=Otxn.MultipleSelectionID
								INNER JOIN Selection S WITH(NOLOCK)
									ON S.SelectionID=MS.SelectionID
								INNER JOIN RequirementMaster RM WITH(NOLOCK)
									ON RM.RequirementID=S.RequirementID
							WHERE 
								RM.ClientID=@CurrentHiredClientID
								AND EM.EmploymentMasterID IN(
								SELECT eOtxn.EmploymentMasterID
									FROM EmploymentOfferAcceptedTXN eOtxn WITH(NOLOCK)		
									WHERE eOtxn.EmploymentOATXNID = @EmploymentOATXNID
									AND eOtxn.CompanyID=@CompanyID
								)
								AND EM.EmploymentOATXNID <> @EmploymentOATXNID
								AND EM.CompanyID=@CompanyID
								GROUP BY eM.EmploymentOATXNID,rm.ClientID	
								ORDER BY COUNT(0) DESC
						  IF(@PreviousHiredEmploymentOATXNID=0)
							 BEGIN
								SELECT TOP 1 @PreviousHiredEmploymentOATXNID=em.EmploymentOATXNID,@PreviousHiredClientID=RM.ClientID
								   FROM EmploymentOfferAcceptedTXN EM WITH(NOLOCK)
									   LEFT JOIN ClientHiringDocument chm WITH(NOLOCK)		
										   ON CHM.EmploymentOATXNID=EM.EmploymentOATXNID
									   INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK)	
										   ON Otxn.OfferAcceptedTXNID=em.OfferAcceptedTXNID
									   INNER JOIN MultipleSelection MS WITH(NOLOCK)
										   ON MS.MultipleSelectionID=Otxn.MultipleSelectionID
									   INNER JOIN Selection S WITH(NOLOCK)
										   ON S.SelectionID=MS.SelectionID
									   INNER JOIN RequirementMaster RM WITH(NOLOCK)
										   ON RM.RequirementID=S.RequirementID
								   WHERE EM.EmploymentMasterID IN(
									   SELECT eOtxn.EmploymentMasterID
										   FROM EmploymentOfferAcceptedTXN eOtxn WITH(NOLOCK)		
										   WHERE eOtxn.EmploymentOATXNID = @EmploymentOATXNID
										   AND eOtxn.CompanyID=@CompanyID
									   )
									   AND EM.EmploymentOATXNID <> @EmploymentOATXNID
									   AND EM.CompanyID=@CompanyID
									   GROUP BY eM.EmploymentOATXNID,rm.ClientID	
									   ORDER BY COUNT(0) DESC
							 END
					--check if current and previous client are same then import all documents
					IF(@PreviousHiredEmploymentOATXNID>0)
					   BEGIN
						  IF(@CurrentHiredClientID=@PreviousHiredClientID)
						  	BEGIN	
								INSERT INTO ClientHiringDocument(ClientID,ContractTypeID,IsDocumentVerified,HiringDocumentName,HiringDocument,HiringDocumentLabel,DocumentExtension,DocumentType,ClientDocumentOnContractID,EmploymentOATXNID,CreatedBy,ModifiedBy,CompanyID,IsAuditComplete)
								SELECT ClientID,@ContractTypeID,0,HiringDocumentName,HiringDocument,HiringDocumentLabel,DocumentExtension,DocumentType,NULL,@EmploymentOATXNID,CreatedBy,ModifiedBy,@CompanyID,0 
								FROM ClientHiringDocument c where c.EmploymentOATXNID=@PreviousHiredEmploymentOATXNID
							END
						  ELSE
							BEGIN 
								INSERT INTO ClientHiringDocument(ClientID,ContractTypeID,IsDocumentVerified,HiringDocumentName,HiringDocument,HiringDocumentLabel,DocumentExtension,DocumentType,ClientDocumentOnContractID,EmploymentOATXNID,CreatedBy,ModifiedBy,CompanyID,IsAuditComplete)
								SELECT ClientID,@ContractTypeID,0,HiringDocumentName,HiringDocument,HiringDocumentLabel,DocumentExtension,DocumentType,NULL,@EmploymentOATXNID,CreatedBy,ModifiedBy,@CompanyID,0 
								FROM ClientHiringDocument c where c.EmploymentOATXNID=@PreviousHiredEmploymentOATXNID
								AND c.ClientDocumentOnContractID IN(21,36,37,69)--Employment application -21,I9 -36,W4 -69,Id’s -37
									--State W4,Boon Group form,Obm member enrollment form
							END
					   END
				END
			END


		SELECT ClientHiringDocumentID
			,ClientDocumentOnContractID
			,HiringDocumentName
			,HiringDocumentLabel
			,IsDocumentVerified
			,ClientID
			,ContractTypeID
			,IsAuditComplete
			,em.EmploymentStartDate			
			,CASE WHEN ((IsDocumentVerified IS NULL OR IsDocumentVerified = 0) AND DATEDIFF(dd,em.EmploymentStartDate,GETDATE()) >= 5) THEN
				'RED'
				WHEN ((IsAuditComplete IS NULL OR IsAuditComplete = 0) AND DATEDIFF(dd,em.EmploymentStartDate,GETDATE()) >= 3 AND DATEDIFF(dd,em.EmploymentStartDate,GETDATE()) <= 4) THEN
				'YELLOW'
				ELSE 'NO'
				END ISAuditCompleteColor
		  FROM ClientHiringDocument chm WITH(NOLOCK)	
			  LEFT JOIN Employment em WITH(NOLOCK) ON em.EmploymentOATXNID = chm.EmploymentOATXNID			
		  WHERE chm.EmploymentOATXNID = @EmploymentOATXNID
				  AND chm.CompanyID = @CompanyID
		 
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

