
CREATE PROCEDURE [Usp_SC_Get_SubscibeScore_Or_Get_SubscibeScores]    
-- ==========================================================================================    
-- Author:  Jaimin Patel    
-- Create date: 21 Jan 2025    
-- Description: Get subscribe score entries     
-- EXEC [Usp_SC_Get_SubscibeScore_Or_Get_SubscibeScores]33
-- ==========================================================================================    
-- Add the parameters for the stored procedure here   
@SubscribeScoreId INT          = 0    
AS    
     BEGIN    
         -- SET NOCOUNT ON added to prevent extra result sets from    
         -- interfering with SELECT statements.    
         SET NOCOUNT ON;    
         -- Insert statements for procedure here    
         BEGIN TRY   
               SELECT SubscribeScoreMetaDataId = SubscribeScoreID,   
                    EmailTo = SS.EmailTo,    
                    SS.JobScrapingCompanyID,    
                    JAIScore,    
                    LAIScore,    
                    NoJobs = NoofJobs,    
                    [Time],    
                    SS.IsActive,    
                    SS.CreatedBy,    
                    SS.CreatedDate,    
                    SS.ModifiedBy,    
                    SS.ModifiedDate,    
                    CompanyName = CASE    
                                      WHEN SS.SourceID = 1    
                                      THEN CM.ClientName    
                                      WHEN SS.SourceID = 2    
                                      THEN    
             (    
                 SELECT ClientName    
                 FROM TalentArbor.Dbo.ClientMaster WITH(NOLOCK)    
                 WHERE CompanyID = 1    
                       AND IsActive = 1    
                       AND ClientID = SS.JobScrapingCompanyID    
             )    
                                      ELSE CM.ClientName    
                                  END,    
                    SS.TimeZone,    
                    SS.Hours,    
                    SS.Minutes,    
                    SS.Meridiem,    
                    [Source] = CASE    
                                   WHEN SS.[SourceID] = 1    
                                   THEN '1'    
                                   WHEN SS.[SourceID] = 2    
                                   THEN '2'    
								   WHEN SS.[SourceID] = 3    
                                   THEN '3'
                               END, 
					[SourceName] = CASE    
                                   WHEN SS.[SourceID] = 1    
                                   THEN 'Direct Employer'    
                                   WHEN SS.[SourceID] = 2    
                                   THEN 'SourcePros'    
								   WHEN SS.[SourceID] = 3    
                                   THEN 'Other'
                               END    
             FROM SubscribeScore SS WITH (NOLOCK)
				  INNER JOIN ClientMaster CM WITH (NOLOCK) on SS.JobScrapingCompanyID = CM.ClientID
             WHERE SubscribeScoreID = @SubscribeScoreId					   
               
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
         SET NOCOUNT OFF;    
     END;

GO

