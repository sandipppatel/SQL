
CREATE PROCEDURE[Usp_SC_IsDomainExcluded] 
-- =============================================
-- Author: Aravindhan. R
-- Create date:	21 March 2022
-- Description:	Exluded domain check
-- Exec Usp_SC_IsDomainExcluded 'gmail.com'
-- =============================================
-- Add the parameters for the stored procedure here
@EmailDomain VARCHAR(250) = NULL,
@Flag        INT          = 1
AS
     BEGIN
     SET NOCOUNT ON;         
         IF @Flag = 1
             BEGIN
                 IF NOT EXISTS --if Exclude domain found, returns 1 
                 (
                     SELECT 1
                     FROM DomainExcludeMaster WITH (NOLOCK)
                     WHERE DomainName = @EmailDomain and IsActive = 1
                 )                   
                     BEGIN
                         SELECT 0;
                     END
                 ELSE
                     BEGIN
                         SELECT 1;
                 END;
              END;         
          END;

GO

