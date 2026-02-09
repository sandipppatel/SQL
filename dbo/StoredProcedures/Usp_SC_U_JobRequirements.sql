
  
CREATE PROCEDURE [Usp_SC_U_JobRequirements]  
-- =============================================  
-- Author:  Vishakha Thorave  
-- Create date: 21/04/2021  
-- Description: Get Job Requirements  
-- EXEC Usp_SC_Get_JobRequirements 3762  
  
-- Revised History:  
--  Name : Vishakha thorave  
-- Date : 05/02/2022  
-- DESC :Change the table to update the Indicator Scores  
-- =============================================  
-- Add the parameters for the stored procedure here  
@RequirementID INT = 0,  
@JobTitleText Varchar(200) = NULL,  
@JobDescription Varchar(Max) = NULL,  
@ZipCode INT = 0,  
@JobCollectionID int = 0,  
@Location      VARCHAR(200) = '',  
@JAI decimal (5,2) = NULL,  
@LAI decimal (5,2) = NULL,  
@CreatedBy int = NULL,  
@ClientID INT = NULL  
AS  
     BEGIN  
         SET NOCOUNT ON;  
            BEGIN TRY  
  
     declare @JobTitleID int = 0;  
     declare @ZIPCodeID INT= 0;  
  
  
     IF (@JobTitleID=0 OR @JobTitleID=NULL) AND @JobTitleText IS NOT NULL AND @JobTitleText <> ''  
             BEGIN  
    EXEC Usp_SC_IU_JobTitleMaster  
     @JobTitleID OUTPUT,  
     @JobTitleText;  
             END;  
  
    IF(@ZIPCodeID = 0 OR @ZIPCodeID IS NULL)  
            BEGIN  
                SELECT TOP 1 @ZIPCodeID = zipcodeid  
                FROM zipcodemaster WITH (nolock)  
                WHERE zipcode = RTRIM(LTRIM(@ZIPCode));  
            END;  
  
     Update RequirementMaster   
       set   
      RequirementJobDescription = @JobDescription  
         ,JobTitleID=@JobTitleID  
    where    
      RequirementID  = @RequirementID   
      update AddressMaster   
      set   
          ZIPCodeID =@ZIPCodeID   
               where AddressID=(select AddressID from RequirementLocation  WITH (nolock) where RequirementID =@RequirementID)   
        
        
  
   EXEC Usp_SC_IU_RequirementIndicator @RequirementID,@JobCollectionID, @JAI,@LAI,@CreatedBy,@ClientID,1  
  
   select 1;  
            END TRY  
         BEGIN CATCH  
   select 0;  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END

GO

