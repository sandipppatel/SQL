CREATE PROCEDURE [usp_Get_OfferAcceptetContract_Approval]
	@OfferAcceptedID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT 
				ss.SelectionID,
				ss.CandidateID,
				ss.RequirementID,
				oam.ContractTypeID,
				CandidateName=isnull(CM.FirstName,'') +' '+ isnull(CM.LastName,''),				
				RM.RequirementCode,
				CLIENT.ClientName,
				AMSDM='kamalverma@rangam.com'+';'+isnull(STUFF((
						SELECT ';' + UM.UserEmail
						FROM UserMaster UM WITH (NOLOCK)
						WHERE um.UserID in(RU.AccountManager,RU.ResourceCoordinator)
						FOR XML Path('')
						), 1, 1, ''),'')
    		 FROM OfferAcceptedMaster oam WITH(NOLOCK)
					INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
						on oTxn.OfferAcceptedID=oam.OfferAcceptedID
					INNER JOIN MultipleSelection ms WITH(NOLOCK)
						on ms.MultipleSelectionID=oTxn.MultipleSelectionID
					INNER JOIN Selection ss WITH(NOLOCK)
						on ss.SelectionID=ms.SelectionID
					INNER JOIN CandidateMaster CM WITH(NOLOCK)
						ON CM.CandidateID=SS.CandidateID
					INNER JOIN RequirementMaster RM 
						ON RM.RequirementID=SS.RequirementID
					INNER JOIN RequirementUserTxn RU WITH(NOLOCK)
						ON RU.RequirementID=SS.RequirementID					

					INNER JOIN ClientMaster CLIENT  ON CLIENT.ClientID=RM.ClientID
				WHERE oam.OfferAcceptedID=@OfferAcceptedID
	


		exec Usp_OfferAcceptedContractTXN_ByOfferAccpeted  @OfferAcceptedID

		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

