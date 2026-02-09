
CREATE PROCEDURE [Usp_SC_IU_RequirementIndicator]  
-- =============================================  
-- Author:  Sunil Patel  
-- Create date: 16th Nov 2022  
-- Description: Insert or update Requirement Indicator  
-- EXEC Usp_SC_IU_RequirementIndicator 6715,50,70  
-- =============================================  
@RequirementID int,  
@JobCollectionID int,  
@JAI decimal (5,2) = NULL,  
@LAI decimal (5,2) = NULL,  
@CreatedBy int = NULL,  
@ClientID INT = NULL,  
@ModifyClick int= 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  BEGIN TRANSACTION;  
  
   IF EXISTS (Select 1 from RequirementIndicator Where RequirementID =@RequirementID)  
   BEGIN  
     UPDATE [dbo].[RequirementIndicator]       
    SET   
    [AAI] = @JAI  
    ,[TAI] =  @LAI  
    ,[ScoreDate] =  getdate()  
    WHERE   
     RequirementID = @RequirementID  
      
   END  
   ELSE  
   BEGIN  
    INSERT INTO [dbo].[RequirementIndicator]  
       ([RequirementID]  
       ,[AAI]  
       ,[TAI]  
       ,[ScoreDate])  
    VALUES  
       (  
      @RequirementID,  
      @JAI,  
       @LAI,  
       getdate()  
     )         
  END   
  --select @@ROWCOUNT  
  COMMIT TRANSACTION;  
  
  IF @ModifyClick = 0  
  --INSERT INTO ScannedViewJob  
   EXEC Usp_SC_I_ScannedViewJob @JobCollectionID,@CreatedBy,@ClientID,@ModifyClick  
  ELSE  
   EXEC USP_SC_Get_EmployerJobScanCount @ClientID  
  
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
 SELECT 0;  
  EXEC dbo.Usperrorhandling;               
 END CATCH;  
END;

GO

