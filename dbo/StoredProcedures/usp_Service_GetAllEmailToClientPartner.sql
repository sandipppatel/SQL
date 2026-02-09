-- =============================================
-- Author:		Haresh Kyada
-- Create date: 19/07/2016
-- Description: get ClientPartneremail  to genrate send new requirement created
-- Parameters	:	Exec [usp_Service_GetAllEmailToClientPartner]
-- =============================================
CREATE PROCEDURE [usp_Service_GetAllEmailToClientPartner]
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			
			SELECT TOP 10 ClientPartnerEmailID FROM ClientPartnerEmail WITH(NOLOCK) WHERE IsMailSent=0
			ORDER BY ClientPartnerEmailID DESC 
				
	END TRY       
	  BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

