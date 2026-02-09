
CREATE PROCEDURE [Usp_RTN_GetAll_ClientHiringDocument]
	-- =============================================
	-- Author: Sandip Patel
	-- Create date	: 10-22-2019
	-- Description	: Get All ClientHiringDocument for individual Candidate
	-- Parameters	: Exec [Usp_RTN_GetAll_ClientHiringDocument] @CandidateID = 1242384
	-- =============================================
	@CandidateID INT = 0
	,@RequirementID INT  = 0
	,@IsBoarding INT  = 1 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @EmploymentOATXNID INT  = 0,  @ProfileSiteURL VARCHAR(200)= NULL;
             SELECT @ProfileSiteURL = URLName
             FROM WebsiteURL WITH (NOLOCK)
             WHERE URLID = 8;
				
						
			 SELECT TOP 1  @EmploymentOATXNID = EmploymentOATXNID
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
					 AND ((@IsBoarding > 0 AND OAM.HiringStatusID = 1 ) OR (@IsBoarding = 0 and 1=1))
					 AND ((@RequirementID > 0 and Rm.RequirementID = @RequirementID)
					   OR (@RequirementID <=0 and 1 = 1))

			IF (@EmploymentOATXNID > 0 )
			 BEGIN	
			 SELECT ClientHiringDocumentID
						,ClientID
						,ContractTypeID
						,IsDocumentVerified
						,HiringDocumentName
						-- ,HiringDocument
						--http://dev.sourcepros.com/talentnetwork/MyBase/GetClientHiringDocumentByCandidate/41454?cid=1188070
						,CONVERT( VARCHAR(200), @ProfileSiteURL) + RTRIM(LTRIM(STR(ClientHiringDocumentID)))+ '?cid='+ CONVERT(VARCHAR(20), @CandidateID) [ClientHiringDocumentFileURL]
						,HiringDocumentLabel
						,DocumentExtension
						,DocumentType
						,ClientDocumentOnContractID
						,EmploymentOATXNID
						,CreatedBy
						,ModifiedBy FROM ClientHiringDocument WITH(NOLOCK)
						WHERE EmploymentOATXNID = @EmploymentOATXNID
						AND IsFromCandidate = 1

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

