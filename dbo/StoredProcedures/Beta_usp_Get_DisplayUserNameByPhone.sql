  
-- =============================================  
-- Author        : Final Patel  
-- Create date   : 2025-04-09  
-- Description   : Get DisplayUserName from UserMaster by cleaning and matching the phone number  
-- Parameters    : EXEC [dbo].[Beta_usp_GetDisplayUserNameByPhone] @PhoneNumber = '1234567890'  
-- =============================================  
  
CREATE PROCEDURE [dbo].[Beta_usp_Get_DisplayUserNameByPhone]  
    @PhoneNumber VARCHAR(20)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    -- Remove '+1' if it exists at the start of the input number  
    DECLARE @CleanPhone VARCHAR(20);  
    SET @CleanPhone = @PhoneNumber;  
  
    IF LEFT(@CleanPhone, 2) = '+1'  
        SET @CleanPhone = SUBSTRING(@CleanPhone, 3, LEN(@CleanPhone) - 2);  
  
    -- Remove dashes from the input number  
    SET @CleanPhone = REPLACE(@CleanPhone, '-', '');  
  
    -- Return only one matching DisplayUserName  
    SELECT TOP 1 DisplayUserName   
    FROM UserMaster WITH (NOLOCK)  
    WHERE REPLACE(REPLACE(WorkPhone, '-', ''), '+1', '') = @CleanPhone;  
END;

GO

