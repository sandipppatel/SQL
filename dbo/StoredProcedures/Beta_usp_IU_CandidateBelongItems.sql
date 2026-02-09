
CREATE PROCEDURE [Beta_usp_IU_CandidateBelongItems]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 04/21/2021	
	-- Parameters	:	
-- =============================================
-- Add the parameters for the stored procedure here		
@OfferAcceptedID INT=0
,@CandidateID INT=0
,@CompanyID TINYINT=NULL
,@CreatedBy INT=NULL
,@KeyPairType KeyPairType READONLY

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	
	IF @CompanyID=0
		BEGIN
			SET @CompanyID=1
		END
	IF(@CreatedBy=0 OR @CreatedBy IS NULL)
		BEGIN	
			SET @CreatedBy=55
		END

	IF(@CandidateID>0 and @OfferAcceptedID>0) 
		BEGIN
			UPDATE CandidateBelongItemTxn SET KeyValue=act.KeyValue
			FROM CandidateBelongItemTxn INNER JOIN @KeyPairType act on act.KeyText=CandidateBelongItemTxn.KeyText
			WHERE CandidateBelongItemTxn.CompanyID=@CompanyID 
			AND CandidateBelongItemTxn.CandidateID=@CandidateID
			AND CandidateBelongItemTxn.OfferAcceptedID=@OfferAcceptedID

			INSERT INTO [dbo].CandidateBelongItemTxn(OfferAcceptedID,CandidateID,KeyText,KeyValue,CreatedBy,CreatedDate,CompanyID)
			SELECT @OfferAcceptedID,@CandidateID,s.KeyText,s.KeyValue,@CreatedBy,GETDATE(),@CompanyID
			FROM @KeyPairType s 
			WHERE S.KeyText NOT IN (SELECT KeyText FROM  CandidateBelongItemTxn ac WITH(NOLOCK)
			WHERE AC.CompanyID=@CompanyID
				AND AC.CandidateID=@CandidateID
				AND AC.OfferAcceptedID=@OfferAcceptedID)
			
			select 1
	END	
	else
		begin
			select 0
		end
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

