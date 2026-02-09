
CREATE PROCEDURE [Usp_SC_Get_JobRequirementShifts]  
-- =============================================  
-- Author:Vishakha Thorave  
-- Create date: 4 April 2022  
-- Description: Get Job Requirements  
-- EXEC Usp_SC_Get_JobRequirementShifts 3753   
  
-- Revised History:  
--  Name : Vishakha thorave  
-- Date : 05/02/2022  
-- DESC :To find and update SourceAbled logged in clientid into sourcepros  
  
-- Modified sp to add Timezone ID in post job by Aravindhan on 27-Apr-2023  
-- =============================================  
-- Add the parameters for the stored procedure here  
@RequirementID INT = 0,  
@ClientID INT = 0  
AS  
     BEGIN  
         SET NOCOUNT ON;  
         BEGIN TRY  
  
      SELECT @ClientID = ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID = @ClientID  
           
                  SELECT   
        rm.RequirementID  
        ,rst.RequirementShiftTimingID  
        ,COALESCE(rst.RequirementShiftTimingFrom,'N/A') RequirementShiftTimingFrom  
        ,COALESCE(rst.RequirementShiftTimingTo,'N/A') RequirementShiftTimingTo  
        ,COALESCE(rst.RequirementHoursPerWeek,0) RequirementHoursPerWeek  
        ,COALESCE(rst.FirstTimeZoneId,0) TimeZoneID  
        ,(TZ.shortName) TimeZoneCode  
      from   
         RequirementMaster rm WITH (NOLOCK)  
         inner join RequirementShiftTimings rst WITH (NOLOCK)  
       on rm.RequirementID =rst.RequirementID  
      left join Timezone TZ  WITH (NOLOCK)  
       on TZ.Id = rst.FirstTimeZoneId  
            where rm.RequirementID = @RequirementID    
            --And rm.ClientID = CASE WHEN @ClientID=0 THEN rm.ClientID ELSE @ClientID END                
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END

GO

