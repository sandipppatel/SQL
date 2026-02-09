CREATE PROCEDURE [dbo].[USP_AI_Get_CandidateList]     
-- =============================================     
-- Author : Sunil Jadhav     
-- Create date : 17-05-2024     
-- Description : Get candidate list       
-- exec dbo.[USP_AI_Get_CandidateList]     
--    
-- Important:    
-- Note : For Dev/Staging/UAT, the output will return only 1 CandidateID and . When moving to production, please update the limit to 100 or as required.    
--    
--Change History         
--Sr,No      Name                  Date              CAB ID/Reason                                                                      Changes          
-- 1       Kushal K P           29 APR 2025     Added CompanyID and SourceID to output in USP_AI_Get_CandidateList.             Added CompanyID and SourceID param in output         
-- ==============================================     
     
-- DECLARE     
AS     
BEGIN     
    BEGIN TRY     
        SET NOCOUNT ON;     
      
        IF OBJECT_ID('tempdb..#CandiList') IS NOT NULL     
        BEGIN     
            DROP TABLE #CandiList;     
        END     
      
        
 DECLARE @Now DATETIME = GETDATE();     
  DECLARE @CutoffDate DATETIME;     
     
        -- Set cutoff based on weekday and time     
 IF DATEPART(WEEKDAY, @Now) BETWEEN 2 AND 6 -- Monday to Friday     
    AND CAST(@Now AS TIME) BETWEEN '07:30:00' AND '17:30:00'     
        BEGIN     
            SET @CutoffDate = DATEADD(DAY, -2, @Now);     
        END     
   ELSE     
        BEGIN     
            SET @CutoffDate =  DATEADD(YEAR, -2, @Now);     
        END     
     
     
        ;WITH Cand as (     
            Select       
                top 2000  Cm.CandidateID , Cm.CompanyID -- Added CompanyID here    
            from CandidateMaster CM WIth (NOLOCK)     
                Inner JOIN DisplayCandidateResume DCR WIth (NOLOCK) ON CM.CandidateID=DCR.CandidateID     
            WHERE       
            NOT Exists (SELECT 1 From AIDataLake.DBO.CandidateInformationMetaData CI WIth (NOLOCK) WHERE Cm.CandidateID = CI.CandidateID)     
            AND NOT Exists (SELECT 1 From DBO.CandidateResumeAIParsedTxn PA WIth (NOLOCK) WHERE PA.CandidateID = CM.CandidateID)     
            -- AND CAST(Cm.ProfileUpdatedOn AS DATE) > '2025-04-24'     
            AND Cm.ProfileUpdatedOn >= @CutoffDate     
            ORDER By Cm.ProfileUpdatedOn DESC     
            )     
                      
            Select DISTINCT top 20 c.CandidateID, C.CompanyID  INTO #CandiList  from Cand C -- Added CompanyID here    
                Inner JOIN DisplayCandidateResume DCR WIth (NOLOCK) ON c.CandidateID = DCR.CandidateID     
                WHERE  LEN([dbo].[Udf_SC_StripHTML](DCR.HTMLResumeContent)) > 250 and C.CompanyID > 0 -- Added CompanyID here    
      
      
                      
      
            Insert into DBO.CandidateResumeAIParsedTxn(CandidateID, IsUsedAI3)   
            Select  CandidateID, 1  from #CandiList       
      
      
            SELECT    
                CandidateID,    
                CompanyID, -- Added CompanyID here    
                CASE    
                    WHEN CompanyID = 1 THEN 1   
                    WHEN CompanyID = 14 THEN 2   
                    ELSE NULL   
                END AS SourceID   
            FROM    
                #CandiList;   
   
      
            DROP TABLE #CandiList     
      
        SET NOCOUNT OFF;     
    END TRY     
    BEGIN CATCH     
        EXEC dbo.uspErrorHandling;     
    END CATCH;     
END

GO

