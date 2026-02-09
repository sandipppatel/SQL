
CREATE PROCEDURE [dbo].[Usp_AI_Get_RequirementList_ByCandidateLocation_ReverseARTIE]    
-- =============================================    
-- Author     : Sunil Jadhav   
-- Create date: 18/Aug/2025   
-- Description: Fetch Requirements based on CandidateID Location within 50 Miles redius 
-- ===============================================  
--Change History 
--Sr.No   Name        date                Change 
-- ===============================================
--DECLARE 
@CandidateID INT = 0,   
@Miles       INT = 0
AS    
BEGIN    
    BEGIN TRY    
        SET NOCOUNT ON; 

		DECLARE @CID int = 0 



IF OBJECT_ID('tempdb..#ZipCodes') IS NOT NULL
    DROP TABLE #ZipCodes;

		CREATE TABLE #ZipCodes (ZID INT IDENTITY (1,1),ZipCode NVARCHAR(15) )


DECLARE @count INT =0,  
           @Counter INT =0,  
		   @ZipCodeID INT =0
      
      SET @count= 1
      SET @Counter=1  
   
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
 
BEGIN  
    BEGIN TRY  
        -- Fetch CandidateID
       
        
        IF @CandidateID > 0
        BEGIN
            -- Fetch ZipCodeID for the Candidate
       SELECT @ZipCodeID = ZipCodeID , @CID = CompanyID
	   FROM TalentArbor.DBO.[Beta_vw_Candidate_Address] WHERE CandidateID = @CandidateID;
        END
		 
        -- Proceed if ZipCodeID is valid
        IF @ZipCodeID <> 0 
        BEGIN  
            IF @Miles = 0 OR @Miles IS NULL  
            BEGIN  
                SET @Miles = 50;  -- Default radius
            END

            DECLARE @OLat FLOAT, @OLong FLOAT;  
            DECLARE @GEO1 GEOGRAPHY = NULL;

            -- Get the latitude and longitude for the ZipCodeID
            SELECT @OLat = zm.Latitude, @OLong = zm.Longitude
            FROM TalentArbor.DBO.ZIPCodeMaster ZM WITH (NOLOCK)
            WHERE zm.ZIPCodeID = @ZipCodeID;

            -- Check if latitude and longitude are valid, otherwise skip
            IF @OLat IS NOT NULL AND @OLong IS NOT NULL
            BEGIN
                -- Query to get zip codes within the radius and insert into #ZipCodes
                BEGIN TRY
                    INSERT INTO #ZipCodes(ZIPCode)
                    SELECT zm.ZIPCode 
                    FROM TalentArbor.DBO.ZIPCodeMaster zm WITH (NOLOCK)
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
    --SET @Counter = @Counter + 1;  
END

IF @CID >0
BEGIN
   SELECT RL.RequirementID  , RM.CompanyID                   
     FROM TalentArbor.DBO.RequirementLocation RL WITH (NOLOCK)    
	    INNER JOIN TalentArbor.DBO.RequirementMaster RM WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID
        INNER JOIN TalentArbor.DBO.AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                        
        INNER JOIN TalentArbor.DBO.ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                                        
       WHERE RL.CompanyID = @CID 
        AND ZCM.ZipCode IN (Select Distinct ZipCode From #ZipCodes)  
		AND EXISTS(Select 1 
			FROM TalentArbor.dbo.VW_RequirementStatusDetail VRS WITH(NOLOCK) 
			WHERE StatusID IN (1, 11) and VRS.RequirementID = RL.RequirementID )
END


 END TRY    
    BEGIN CATCH    
        EXEC dbo.uspErrorHandling;    
    END CATCH;    
END

GO

