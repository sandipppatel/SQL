CREATE PROCEDURE [Beta_Usp_Career_GetAll_ClientHiringDocumentByCandidateID]
	-- =============================================
	-- Author: Vaibhavi Raval
	-- Create date	: 31 Oct 2019
	-- Description	: Get All ClientHiringDocument for individual Candidate
	-- Parameters	: Exec [Beta_Usp_Career_GetAll_ClientHiringDocumentByCandidateID] @CandidateID = 1188070

	-- Modified By  : Sweta Rana
	-- Modified Date: 31-10-2019
	-- Added New Paramater @ClientHiringDocumentID 
	-- =============================================
	@CandidateID INT = 0
	,@RequirementID INT  = 0
	,@ClientHiringDocumentID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @EmploymentOATXNID INT  = 0,  @ProfileSiteURL VARCHAR(200)= NULL, @ReqID INT  = 0;
             SELECT @ProfileSiteURL = URLName
             FROM WebsiteURL WITH (NOLOCK)
             WHERE URLID = 2;
				
						
			 SELECT TOP 1  @EmploymentOATXNID = EmploymentOATXNID, @ReqID = RM.RequirementID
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
					 AND ((@RequirementID > 0 and Rm.RequirementID = @RequirementID)
					   OR (@RequirementID <=0 and 1 = 1))
					  

			IF (@EmploymentOATXNID > 0 )
			 BEGIN	
			 SELECT ClientHiringDocumentID
						,ClientID
						,ContractTypeID
						,IsDocumentVerified
						,HiringDocumentName
						,HiringDocument
						,CONVERT( VARCHAR(200), @ProfileSiteURL) + RTRIM(LTRIM(STR(ClientHiringDocumentID))) [ClientHiringDocumentFileURL]
						,HiringDocumentLabel
						,DocumentExtension
						,DocumentType
						,ClientDocumentOnContractID
						,EmploymentOATXNID
						,CreatedBy
						,ModifiedBy
						,@ReqID AS RequirementID FROM ClientHiringDocument WITH(NOLOCK)						
						WHERE EmploymentOATXNID = @EmploymentOATXNID
						AND IsFromCandidate = 1
						 AND ((@ClientHiringDocumentID > 0 and ClientHiringDocumentID = @ClientHiringDocumentID)
					   OR (@ClientHiringDocumentID <=0 and 1 = 1))

			END
			ELSE
			BEGIN
			 SELECT * FROM DBO.UDF_GetSPStatusAndMessage(0, 35);
			END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling	
		SELECT *
             FROM DBO.UDF_GetSPStatusAndMessage(0, 35);	
	END CATCH;
END

GO

