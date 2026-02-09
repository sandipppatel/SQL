CREATE PROCEDURE [Beta_usp_GetAll_CandidateBelongItems] 
--====================================================
	--Author		:Haresh Kyada
	--Created ON.	:04/21/2021		
--====================================================
@CandidateID INT=0
,@OfferAcceptedID INT = 0 
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		--SET -1 FROM ACKNOLODGE CANDIDATE UPDATE REFERENCE BASED ON REQUEST		
		SELECT  	
			CandidateBelongItemTxnID
			,OfferAcceptedID
			,CandidateID
			,KeyText
			,KeyValue
			,CreatedBy
			,CreatedDate
			,CompanyID	
		FROM CandidateBelongItemTxn cref WITH (NOLOCK)		 
		WHERE cref.CandidateID=@CandidateID	AND cref.OfferAcceptedID=@OfferAcceptedID		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

