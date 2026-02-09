CREATE PROCEDURE [Beta_usp_IU_API_TokensManager]  
-- =============================================  
-- Author :Kruti Tur  
-- Create date : 14-Mar-2024  
-- EXEC Beta_usp_IU_API_TokensManager['','','','','',1]  
-- =============================================  
@TokenID INT=0,  
@TokenKey nVARCHAR(1000)= NULL,  
@IssuedOn DATETIME =NULL,  
@ExpiresOn DATETIME =NULL,  
@CreatedOn DATETIME =NULL,  
@CompanyID INT =0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT  
    INSERT INTO [dbo].TokenManagerTxn(TokenKey,IssuedOn,ExpiresOn,CreatedOn,CompanyID)  
    VALUES(@TokenKey,@IssuedOn,@ExpiresOn,@CreatedOn,@CompanyID)  
    SET @ID = IDENT_CURRENT('TokenManagerTxn')  
    SELECT 1  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  SELECT 0;  
 END CATCH;  
END

GO

