
CREATE PROCEDURE [Usp_SC_Check_IsClientExist]
 -- ============================================= 
-- Author		: Haresh Kyada
-- Create date	: 10 NOV 2022
-- Description	: get ClientExists for check remote validation 
-- Parameters	:	Exec Usp_SC_Check_IsClientExist 'rangam' 
-- ============================================= 
@ClientName VARCHAR(100) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             SELECT ClientID
             FROM ClientMaster WITH (NOLOCK)
             WHERE UPPER(LTRIM(RTRIM(ClientName))) = UPPER(LTRIM(RTRIM(@ClientName)))                   
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

