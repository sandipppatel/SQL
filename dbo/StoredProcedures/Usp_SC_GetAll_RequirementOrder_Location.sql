
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_RequirementOrder_Location]  
-- =============================================  
   
-- Author:  Aravindhan      
-- Create date: 09-JUNE-2025    
-- Description: Get all status with count for my job order      
-- EXEC Usp_SC_GetAll_RequirementOrder_Location 110,3      
--=========Change history====================================      
    
---- SR.NO     Change Date           Changed By          Reason                    
       
---- =============================================    
  
 @ClientID AS INT = 0,  
 @TalentChannelID  AS INT  = 0  
 AS  
 BEGIN  
    BEGIN TRY  
             SET NOCOUNT ON;  

                   DECLARE @CompanyID INT = 0;    
    
        -- Set CompanyID based on TalentChannelID    
				IF @TalentChannelID = 2    
					SET @CompanyID = 14;    
				ELSE IF @TalentChannelID = 3    
					SET @CompanyID = 1;    
              
                  
                    BEGIN  
                             SELECT   
                        CM.CityID AS Id,   
                        ISNULL(CM.CityName, '') + ', ' + ISNULL(SM.StateName, '') AS Label,   
                        Count(RM.RequirementId)  AS [Count]  
                          FROM DBO.RequirementMaster RM WITH (NOLOCK)  
                           LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)  
                            ON RM.RequirementID = RL.RequirementID  
                           LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)  
                            ON RL.AddressID = AM.AddressID  
                           LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)  
                            ON AM.ZIPCodeID = ZCM.ZIPCodeID  
                           LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)  
                            ON CM.CityID = ZCM.CityID   
                           LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)  
                    ON SM.StateID = CM.StateID  
                        WHERE RM.ClientId = @ClientID AND CM.CityID IS NOT NULL 
						 AND (    
                (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))    
                OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)    
						)    
                        Group BY CM.CityID, ISNULL(CM.CityName, '') + ', ' + ISNULL(SM.StateName, '') ORDER BY Count(RM.RequirementID) DESC  
                    END  
                   
                    
                           
  
   SET NOCOUNT OFF;  
  END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
    END CATCH;  
END

GO

