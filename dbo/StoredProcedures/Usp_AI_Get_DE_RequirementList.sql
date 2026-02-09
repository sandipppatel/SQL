

CREATE PROCEDURE [dbo].[Usp_AI_Get_DE_RequirementList]        
-- =============================================        
-- Author      : Sunil Jadhav        
-- Create date : 03-07-2025       
-- Description : Get DE Requirement list          
-- exec dbo.[Usp_AI_Get_DE_RequirementList]    
-- =============================================    
AS        
BEGIN        
    BEGIN TRY        
        SET NOCOUNT ON;   
   
IF OBJECT_ID('tempdb..#CandidateID') IS NOT NULL   
    DROP TABLE #CandidateID;   
   
IF OBJECT_ID('tempdb..#Requirements') IS NOT NULL   
    DROP TABLE #Requirements;   
   
IF OBJECT_ID('tempdb..#ZipCodes') IS NOT NULL   
    DROP TABLE #ZipCodes;   
   
  CREATE TABLE #CandidateID(CID INT IDENTITY (1,1),CandidateID INT )   
  CREATE TABLE #Requirements(RID INT IDENTITY (1,1),RequirementID INT )   
  CREATE TABLE #ZipCodes (ZID INT IDENTITY (1,1),ZipCode NVARCHAR(15) )   
  
  INSERT INTO #CandidateID (CandidateID)   
    EXEC [USP_AI_RW_DE_CandidateList];    

DECLARE  @count INT =0,     
         @Counter INT =0,     
         @CandidateID INT =0,   
         @ZipCodeID INT =0,   
         @Miles INT =0   
         
      SET @count = (select count(*) from  #CandidateID)     
      SET @Counter = 1     
      
 -- Create a temporary table to store error details   
IF OBJECT_ID('tempdb..#ErrorLog') IS NOT NULL   
    DROP TABLE #ErrorLog;   
   
CREATE TABLE #ErrorLog (   
    ErrorID INT IDENTITY(1,1),   
    CandidateID INT,   
    ZipCodeID INT,   
    ErrorMessage NVARCHAR(4000)   
);   
   
-- Main loop to process each candidate   
WHILE (@Counter <= @count)     
BEGIN     
    BEGIN TRY     
        -- Fetch CandidateID   
        SELECT @CandidateID = CandidateID FROM #CandidateID WHERE CID = @Counter;   
           
        IF @CandidateID > 0   
        BEGIN   
            -- Fetch ZipCodeID for the Candidate   
            SELECT @ZipCodeID = ZipCodeID FROM [Beta_vw_Candidate_Address] WHERE CandidateID = @CandidateID;   
        END   
   
        -- Proceed if ZipCodeID is valid   
        IF @ZipCodeID <> 0    
        BEGIN     
            IF @Miles = 0 OR @Miles IS NULL     
            BEGIN     
                SET @Miles = 25;  -- Default radius   
            END   
   
            DECLARE @OLat FLOAT, @OLong FLOAT;     
            DECLARE @GEO1 GEOGRAPHY = NULL;   
   
            -- Get the latitude and longitude for the ZipCodeID   
            SELECT @OLat = zm.Latitude, @OLong = zm.Longitude   
            FROM ZIPCodeMaster ZM WITH (NOLOCK)   
            WHERE zm.ZIPCodeID = @ZipCodeID;   
   
            -- Check if latitude and longitude are valid, otherwise skip   
            IF @OLat IS NOT NULL AND @OLong IS NOT NULL   
            BEGIN   
                -- Query to get zip codes within the radius and insert into #ZipCodes   
                BEGIN TRY   
                    INSERT INTO #ZipCodes(ZIPCode)   
                    SELECT zm.ZIPCode    
                    FROM ZIPCodeMaster zm WITH (NOLOCK)   
                    WHERE (6371 * ACOS(   
                            COS(RADIANS(@OLat)) * COS(RADIANS(zm.Latitude)) * COS(RADIANS(zm.Longitude) - RADIANS(@OLong)) +    
                            SIN(RADIANS(@OLat)) * SIN(RADIANS(zm.Latitude))   
                        )) <= @Miles;   
                END TRY   
                BEGIN CATCH   
                    -- Log the error into the error log table   
                    INSERT INTO #ErrorLog (CandidateID, ZipCodeID, ErrorMessage)   
                    VALUES (@CandidateID, @ZipCodeID, 'Error in floating-point calculation or invalid latitude/longitude');   
                END CATCH   
            END   
        END   
    END TRY   
    BEGIN CATCH   
        -- Log the error into the error log table and continue with the next candidate   
        INSERT INTO #ErrorLog (CandidateID, ZipCodeID, ErrorMessage)   
        VALUES (@CandidateID, @ZipCodeID, 'Unexpected error occurred');   
    END CATCH   
       
    -- Increment the counter to move to the next candidate   
    SET @Counter = @Counter + 1;     
END   
       
   IF OBJECT_ID('tempdb..#TempJobs') IS NOT NULL     
        BEGIN     
            DROP TABLE #TempJobs;     
        END 

 CREATE TABLE #TempJobs (JobCollectionID INT ,SourceID INT)

 INSERT INTO #TempJobs (JobCollectionID,SourceID)

Select TOP 500 JobCollectionID,3 AS  SourceID  
from JobCollection JC WITH (NOLOCK)   
WHERE  ExpirationDate > GETDATE()   
AND NOT Exists(select 1 from [AIDataLake].[dbo].[RequirementsMetaData] aI with(NOLOCK)   
                               where aI.[RequirementID] = JC.JobCollectionID)   
 AND Jc.ZipCode IN (Select Distinct ZipCode From #ZipCodes)   
 AND NOT Exists(select 1 FROM JobCollectionAIParsedTxn WHERE JC.JobCollectionID= JobCollectionAIParsedTxn.JobCollectionID)
   ORDER BY JobCollectionID DESC


 Insert into DBO.JobCollectionAIParsedTxn(JobCollectionID, SourceID)   
        Select  JobCollectionID,SourceID from #TempJobs
		

		 Select  JobCollectionID,SourceID from #TempJobs


--Select Distinct ZipCode from #ZipCodes   
--Select * from #ErrorLog   
   
SET NOCOUNT OFF;        
    END TRY        
    BEGIN CATCH        
        EXEC dbo.uspErrorHandling;        
    END CATCH;        
END

GO

