
CREATE PROCEDURE [Usp_SC_Get_ClientNameForWorkEmail]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 12-14-2021
-- Description	: Get Client Name on passing partial email
-- EXEC Command : Exec [usp_SC_Get_ClientNameForWorkEmail] 'rangam.com'						
-- =============================================
 @partialemail varchar(50) = null
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT  CM.ClientName,CM.ClientID from Domainmaster DM WITH (NOLOCK)
	INNER JOIN clientmaster CM WITH (NOLOCK) ON DM.ClientID = CM.ClientID 
	WHERE DM.EmailDomain LIKE '%' + @partialemail + '' 	  		     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

