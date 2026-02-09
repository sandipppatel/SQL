CREATE PROCEDURE [USP_IU_ProcessLog]  
-- =============================================  
--  Author : Sunil Jadhav  
-- Create date : 20-03-2024  
-- Description : Insert/update ProcessLog for AI team   
--==============================================  
------------------------------------------------
--DECLARE  
@Data Nvarchar (Max)= NUll 
  
AS  
BEGIN  
 BEGIN TRY  
  
  SET NOCOUNT ON;  
  
If @Data Is Not Null or @Data <>''  
  Begin  
  Insert Into ProcessLog  
          (  
          [Data] ,
		  SourceID,
		  CreatedDate
          )  
  VALUES   
         (  
         @data  
		 ,1,
		 GETDATE()
          )  
   END  
  
  SET NOCOUNT OFF;  
 END TRY  
   BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
   END CATCH;  
END

GO

