
CREATE PROCEDURE[Usp_SC_IsCorrectDomain] 
-- =============================================
-- Author: vishakha Thorave
-- Create date:	30 March 2022
-- Description:	Check domain is corect
-- Exec Usp_SC_IsCorrectDomain 4 ,'rangam.com'
-- =============================================
-- Add the parameters for the stored procedure here
@ClientID        INT          = 0,
@DomainName     VARCHAR(40)  = NULL
AS
     BEGIN
	 declare @IsDomainPresent  INT  = 0;
     SET NOCOUNT ON;         
             BEGIN                
                
                  SET @IsDomainPresent =(SELECT 1
                  FROM DomainMaster WITH (NOLOCK)
                  WHERE ClientID = @ClientID and EmailDomain = @DomainName)
				  select COALESCE( @IsDomainPresent,0)
             END;
     END;

GO

