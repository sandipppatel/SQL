
CREATE PROCEDURE [Beta_usp_Get_CandidateOtherTab]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 4-6-2020
-- Description	: Get Details for Other Tab
-- Parameters	: Exec [Beta_usp_Get_CandidateOtherTab] 1242820,1

					
-- =============================================
 @CandidateID int =0 ,
 @CompanyID tinyint = 1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF(@CandidateID IS NOT NULL AND @CandidateID >0 )
		BEGIN

			SELECT CRDT.CandidateRchilliDetailsTxnID as RchilliDetailsTxnID,
			CRDT.RchilliDetailsText as RchilliDetailsText,
			CRDT.RchilliDetailsTypeID as RchilliDetailsTypeID,
			CRDTM.CandidateRchilliDetailsTypeText as RchilliDetailsTypeText,
			CRDT.CandidateID,
			CRDT.UserID,
			CRDT.CompanyID
			FROM CandidateRchilliDetailsTxn CRDT WITH(NOLOCK)
			LEFT JOIN CandidateRchilliDetailsTypeMaster CRDTM WITH(NOLOCK)
			ON CRDT.RchilliDetailsTypeID=CRDTM.CandidateRchilliDetailsTypeID
			WHERE CRDT.CandidateID = @CandidateID
		END

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

