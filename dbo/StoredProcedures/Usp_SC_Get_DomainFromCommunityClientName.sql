
CREATE PROCEDURE [Usp_SC_Get_DomainFromCommunityClientName]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 28-DEC-2022
-- Description	: Get Domain  Name on passing company Name
-- EXEC Command : Exec [Usp_SC_Get_DomainFromCommunityClientName] 'rangam'						
-- =============================================
 @ClientID INT= 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT TOP 1 CC.DomainName AS EmailDomain  from CommunityClient CC WITH (NOLOCK)
	WHERE CC.ClientID=@ClientID -- LIKE '%' + @CommunityClientName + '%' 	  		     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

