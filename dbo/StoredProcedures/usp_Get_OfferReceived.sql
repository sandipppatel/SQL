
CREATE PROCEDURE [usp_Get_OfferReceived] 
/*
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get Offer Received Master data 
Parameter	:	exec [usp_Get_OfferReceived] 6136
					--Will provide you param soon   
 //IQueryable<OfferReceivedMaster> pds = PersistSvr<OfferReceivedMaster>.SearchBy(p => p.OfferReceivedID == ID)
            //    .Include(ints => ints.OfferReceivedInformations);
*/
 @OfferReceivedID INT = 0,
 @SelectionID INT=0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@OfferReceivedID <> 0)
			BEGIN
				SELECT ORM.OfferReceivedID,
						ORM.IsOfferReceived,
						ORM.OfferReceivedComment,						
						OfferReceivedStartDate=CONVERT(VARCHAR(12),ORI.OfferReceivedStartDate,101),
						OfferReceivedEndDate=CONVERT(VARCHAR(12),ORI.OfferReceivedEndDate,101),
						ORI.BillRateFromClient,
						ORI.PayRateToCandidate,
						ORI.PayRateTypeID,
						SelectedOffer=CASE WHEN ORM.IsOfferReceived=1 THEN 1 ELSE 2 END,
						S.CandidateID,
						S.RequirementID,
						S.SelectionID
				FROM [dbo].OfferReceivedMaster ORM WITH (NOLOCK) 
					INNER JOIN OfferReceivedTXN oTxn WITH (NOLOCK)  ON oTxn.OfferReceivedID=ORM.OfferReceivedID
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID= oTxn.MultipleSelectionID
					INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID= MS.SelectionID
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID= S.SelectionID
					LEFT OUTER JOIN [dbo].OfferReceivedInformation ORI WITH (NOLOCK) ON ORM.OfferReceivedID = ORI.OfferReceivedID
					--LEFT OUTER JOIN [dbo].OfferReceivedTXN ORT WITH (NOLOCK) ON ORM.OfferReceivedID = ORT.OfferReceivedID
					LEFT OUTER JOIN [dbo].PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = ORI.PayRateTypeID
				WHERE ORM.OfferReceivedID = @OfferReceivedID
			END	
		ELSE IF(@SelectionID<>0)
			BEGIN
				SELECT 
					SM.BillRateFromClient,
					SM.PayRateToCandidate,
					SM.PayRateTypeID,
					S.RequirementID,
					S.CandidateID,
					S.SelectionID					
				 FROM [dbo].Selection S WITH (NOLOCK)
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID= S.SelectionID
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID= S.SelectionID					
					INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID= MS.MultipleSelectionID
					INNER JOIN SubmissionMaster  SM WITH (NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID
					INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					LEFT JOIN RequirementRate RRATE WITH (NOLOCK) ON RRATE.RequirementID=RM.RequirementID					
				WHERE S.SelectionID= @SelectionID
			END
			
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

