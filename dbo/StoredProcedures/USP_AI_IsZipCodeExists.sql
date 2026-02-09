
CREATE PROCEDURE [USP_AI_IsZipCodeExists]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 21-03-2025
-- Description : Get flag if zip exists or not for AI team 
-- EXEC [dbo].[USP_AI_IsZipCodeExists] @ZipCode='75008',@CountryName='Unitade stats'
--==============================================
--DECLARE
@ZipCode NVARCHAR (15)=NULL
,@CountryName VARCHAR(100)=NULL
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
DECLARE @CountryID INT =0
		IF @CountryName IS NOT NULL Or @CountryName <>''
		BEGIN
         SET @CountryID = (SELECT CountryID from CountryMaster WHERE CountryName=@CountryName)
         END
  IF (@zipCode IS NOT NULL or @zipCode <>'') AND @CountryID >0
  BEGIN
		 IF EXISTS (
                SELECT 1
                FROM [dbo].[Beta_vw_ZipcodeDetail]
                WHERE ZipCode = @ZipCode AND CountryID = @CountryID
            )
            BEGIN
                -- Return 1 if ZipCode exists
                SELECT 1 AS ZipCodeExists;
            END
          ELSE
            BEGIN
                -- Return 0 if ZipCode does not exist
                SELECT 0 AS ZipCodeExists;
            END
	 END
  
   ELSE
            BEGIN
                -- Return 0 if ZipCode does not exist
                SELECT 0 AS ZipCodeExists;
            END
 

		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

