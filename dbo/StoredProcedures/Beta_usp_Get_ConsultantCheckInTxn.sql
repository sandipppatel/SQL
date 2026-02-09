CREATE PROCEDURE [Beta_usp_Get_ConsultantCheckInTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 04/21/2021	
	-- =============================================
	@CandidateID int=0
	,@OfferAcceptedID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT CheckInID			
		FROM ConsultantCheckInTxn WITH (NOLOCK)
		WHERE CandidateID=@CandidateID
			AND	 OfferAccepetedID= @OfferAcceptedID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

