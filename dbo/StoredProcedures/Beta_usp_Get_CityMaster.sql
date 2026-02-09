  
  
CREATE PROCEDURE [dbo].[Beta_usp_Get_CityMaster]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 06-09-2017  
 -- Description : CityMaster for individual CityID  
 --Parameters : Exec [Usp_Get_CityMaster] @CityID=85456  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@CityID INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  SELECT CityID  
   ,CM.CityName  
   ,CM.StateID
   ,SM.CountryID
  FROM CityMaster CM 
  INNER JOIN StateMaster SM With (nolock) on SM.StateId = CM.StateID
  WHERE CM.CompanyID=@CompanyID  
   AND  CM.CityID = @CityID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

