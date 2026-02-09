
CREATE PROCEDURE[Usp_SC_IsCompanyExist] -- ============================================= -- Author: Drashti Patel -- Create date : 05th June 2017 -- Description : get CompanyExist for check remote validation -- Parameters : Exec [Usp_Is_CompanyExist] 1,'ABC' -- ============================================= 
@CompanyID   INT          = 0,
@CompanyName VARCHAR(100) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             SELECT CompanyID
             FROM CompanyMaster WITH (NOLOCK)
             WHERE UPPER(LTRIM(RTRIM(CompanyName))) = UPPER(LTRIM(RTRIM(@CompanyName)))
                   AND CompanyID <> @CompanyID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

