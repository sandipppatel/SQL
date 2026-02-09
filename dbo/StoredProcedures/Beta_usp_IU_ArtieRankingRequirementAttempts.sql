CREATE PROCEDURE [dbo].[Beta_usp_IU_ArtieRankingRequirementAttempts]  
-- =============================================  
-- Author  : Sandip Patel  
-- Create date : July-12-2024  
-- Description : Insert or update RequirementAttemptDetail for individual   
-- Parameters : Exec [Beta_usp_IU_ArtieRankingRequirementAttempts] 1  
-- ============================================= 
------------------------------------------------
--DECLARE
 @RequirementIDS VARCHAR(MAX) =NULL
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;    
    

  
        IF(@RequirementIDS IS NOT NULL AND @RequirementIDS <> '')  
        BEGIN  
           
            IF OBJECT_ID('tempdb..#RequirementIDS') IS NOT NULL
            BEGIN
                DROP TABLE #RequirementIDS;
            END

        
            CREATE TABLE #RequirementIDS (ID INT IDENTITY(1,1), RequirementID INT);

       
            INSERT INTO #RequirementIDS (RequirementID)
            SELECT Data  
            FROM [dbo].[Split]( @RequirementIDS, ',');

            DECLARE @IDs INT = 1;
            DECLARE @MaxID INT;


         
            SELECT @MaxID = MAX(ID) FROM #RequirementIDS;

            -- Loop through the RequirementIDs
            WHILE @IDs <= @MaxID
            BEGIN
                DECLARE @RequirementID INT;

        
                SET @RequirementID = (SELECT RequirementID FROM #RequirementIDS WHERE ID = @IDs);

            
                IF NOT EXISTS (SELECT 1 FROM ArtieRankingRequirementAttempts WITH(NOLOCK) WHERE RequirementID = @RequirementID)
                BEGIN  
             
                    INSERT INTO [dbo].ArtieRankingRequirementAttempts (  
                        RequirementID, 
                        AttemptCount, 
                        CreatedDate, 
                        SourceID
                    )  
                    VALUES (  
                        @RequirementID,  
                        1, 
                        GETDATE(), 
                        1
                    );  
                END  
                ELSE  
                BEGIN  
              
                    UPDATE [dbo].ArtieRankingRequirementAttempts  
                    SET AttemptCount = AttemptCount + 1,  
                        ModifiedDate = GETDATE()  
                    WHERE RequirementID = @RequirementID;  
                END  

      
                SET @IDs = @IDs + 1;
            END

           
            DROP TABLE #RequirementIDS;

        END  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

