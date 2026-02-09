
CREATE PROCEDURE[Usp_SC_IsClientExist]
 -- ============================================= 
-- Author: Sweta 
-- Create date : 9-7-2019
-- Description : get ClientExists for check remote validation 
-- Parameters : Exec Usp_SC_IsClientExist 1,'ABC' 
-- ============================================= 
@CompanyID   INT          = 0,
@ClientName VARCHAR(100) = NULL,
@ClientTypeID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             SELECT ClientID
             FROM ClientMaster WITH (NOLOCK)
             WHERE UPPER(LTRIM(RTRIM(ClientName))) = UPPER(LTRIM(RTRIM(@ClientName)))
                   AND CompanyID <> @CompanyID AND ClientTypeID = @ClientTypeID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

