CREATE PROCEDURE [Beta_usp_IU_CandidateVisa]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/12/2017
-- Description	: Insert/update CandidateVisa
-- Parameters	: Exec [usp_IU_CandidateVisa] 13,NULL,514514
-- =============================================
-- Add the parameters for the stored procedure here		
      -- @CandidateVisaID INT=0
@VisaID INT=0
,@VisaExpiryDate DATETIME=NULL
,@VisaNote VARCHAR(500)=NULL
,@CandidateID  INT=0
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	
	IF(@CandidateID<>0 AND @VisaID IS NOT NULL AND  @VisaID<>0 )
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM [CandidateVisa] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				BEGIN
					INSERT INTO [dbo].[CandidateVisa](VisaID,VisaExpiryDate,VisaNote,CandidateID,CompanyID)  
					VALUES (@VisaID,@VisaExpiryDate,@VisaNote,@CandidateID,@CompanyID) 				
				END
			ELSE
				BEGIN
					UPDATE  [dbo].[CandidateVisa] 
						SET 
						VisaID=@VisaID
						,VisaExpiryDate=@VisaExpiryDate
						,VisaNote=@VisaNote
						,CompanyID=@CompanyID
						WHERE CandidateID=@CandidateID
				END
		END
	ELSE
		BEGIN
			DELETE [dbo].[CandidateVisa] WHERE CandidateID=@CandidateID				
		END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

