
CREATE PROCEDURE [Beta_usp_IU_CandidateVisaLog]
-- =============================================
-- Author		: HARESH KYADA & SAndip PATEL
-- Create date	: 09 aug 2019
-- Description	: Insert CandidateVisaLog
-- Parameters	: Exec [usp_IU_CandidateVisaLog] 
-- =============================================
-- Add the parameters for the stored procedure here		
@VisaID INT=0
,@VisaExpiryDate DATETIME=NULL
,@VisaNote VARCHAR(500)=NULL
,@CandidateID  INT=NULL
,@CompanyID TINYINT=NULL
,@UserID INT =NULL
,@FromPage Varchar(20)
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
	
	
	 
					INSERT INTO [dbo].CandidateVisaLog (VisaID,VisaExpiryDate,VisaNote,CandidateID,CompanyID, UserID, CreatedDate, FromPage)  
					VALUES (@VisaID,@VisaExpiryDate,@VisaNote,@CandidateID,@CompanyID, @UserID, GETDATE(), @FromPage) 				
	SET NOCOUNT OFF;

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

