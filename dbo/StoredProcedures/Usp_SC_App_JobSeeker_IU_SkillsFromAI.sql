
  CREATE PROCEDURE [Usp_SC_App_JobSeeker_IU_SkillsFromAI] 
  -- =============================================  
-- Author      : Chirag Mankani  
-- Create date : 06 Feb 2024  
-- Description : Insert or Update job seeker skill   
-- =============================================  
 
@SkillNames VARCHAR(MAX)=NULL,  
@CandidateID INT=0 ,  
@CompanyID INT=1

AS  
BEGIN  
  SET NOCOUNT ON;  
  
    BEGIN TRY  
 DECLARE @ID INT=0,@ResumeID INT=0;  
 DECLARE @SkillNameList TABLE (SkillName VARCHAR(255));  
 DECLARE @SkillIDList VARCHAR(MAX) = '';  
 DECLARE @SkillIDListOld VARCHAR(MAX) = '';  
 DECLARE @SkillName VARCHAR(MAX) = '';  
  
  
  -- Split the comma-separated string into individual skill names and insert into a table variable  
  INSERT INTO @SkillNameList (SkillName)  
  SELECT value FROM STRING_SPLIT(@SkillNames, ',');  
  
  -- Iterate through each skill name and check if it exists in the SkillMaster table  
  -- If it doesn't exist, insert it and retrieve its SkillID  
  DECLARE @TempSkillID INT;  
  
  DECLARE SkillCursor CURSOR FOR  
  SELECT SkillName FROM @SkillNameList;  
  
  OPEN SkillCursor;  
  
  FETCH NEXT FROM SkillCursor INTO @SkillName;  
  
  WHILE @@FETCH_STATUS = 0  
  BEGIN  
   IF NOT EXISTS (SELECT 1 FROM SkillMaster WITH (NOLOCK) WHERE SkillName = @SkillName)  
   BEGIN  
    -- Skill doesn't exist, insert it and retrieve its SkillID  
    INSERT INTO SkillMaster (SkillName) VALUES (@SkillName);  
    SET @TempSkillID = SCOPE_IDENTITY();  
   END  
   ELSE  
   BEGIN  
    -- Skill exists, retrieve its SkillID  
    SELECT @TempSkillID = SkillID FROM SkillMaster WITH (NOLOCK) WHERE SkillName = @SkillName;  
   END  
  
   -- Append the SkillID to the list  
   SET @SkillIDList = @SkillIDList + CONVERT(VARCHAR, @TempSkillID) + ',';  
  
   FETCH NEXT FROM SkillCursor INTO @SkillName;  
  END  
  
  CLOSE SkillCursor;  
  DEALLOCATE SkillCursor;  
  
  -- Remove the trailing comma  
  SET @SkillIDList = LEFT(@SkillIDList, LEN(@SkillIDList) - 1);  
  
  --SELECT @SkillIDList AS SkillIDs; -- Return the comma-separated list of SkillIDs  
  SELECT @ResumeID=ResumeID FROM CandidateResume WITH(NOLOCK) WHERE CandidateID=@CandidateID  
              IF (@ResumeID=0)  
     BEGIN  
      INSERT INTO CandidateResume(CandidateID,CompanyID)  
      VALUES(@CandidateID,@CompanyID)  
      SET  @ResumeID=IDENT_CURRENT('CandidateResume')  
     END  
  
       -- SELECT @ResumeID; -- Return the comma-separated list of SkillIDs  
        DECLARE @SkillTxn TT_SC_CandidateSkillsType;  
  
  -- Split the comma-separated string into individual SkillIDs and insert them into the table variable  
     INSERT INTO @SkillTxn (SkillDetailID, SkillID, SkillLevelID, LastUsed, YearsUsed)  
     SELECT 0 AS SkillDetailID,  -- Default value for SkillDetailID  
       value AS SkillID,  
       1 AS SkillLevelID,    -- Default value for SkillLevelID  
       '2024' AS LastUsed,  -- Default value for LastUsed  
       0 AS YearsUsed        -- Default value for YearsUsed  
      FROM STRING_SPLIT(@SkillIDList, ',');  
  
  -- Use the populated table variable in your SQL queries  
  -- For example, you can select data from the table variable  
    
     --Skills  
      IF (SELECT COUNT(1) FROM @SkillTxn)>0  
       BEGIN  
        SELECT @SkillIDListOld=SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID  
        SELECT @SkillIDList=SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID  
        IF(@SkillIDListOld=0)  
         BEGIN  
          INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )    
           VALUES (@ResumeID,@CompanyID )   
          SET  @SkillIDList=IDENT_CURRENT('ResumeSkills')         
         END  
          
        INSERT INTO [dbo].[SkillDetail]  
            ([SkillID]  
            ,[SkillLevelID]  
            ,[LastUsed]  
            ,[YearsUsed]  
            ,[SkillsID]  
            ,[CompanyID])  
        SELECT a.SkillID  
          ,a.SkillLevelID  
          ,a.LastUsed  
          ,a.YearsUsed  
          ,@SkillIDList  
          ,@CompanyID  
        FROM @SkillTxn a  
         WHERE (a.SkillDetailID = 0 OR a.SkillDetailID IS NULL)  
          AND (a.SkillID IS NOT NULL OR a.SkillID<>0)  
          AND a.SkillID NOT IN(SELECT SkillID from SkillDetail WITH (NOLOCK) WHERE SkillsID=@SkillIDList)  
      
        UPDATE [dbo].SkillDetail  
         SET SkillID = a.SkillID  
          ,[SkillLevelID] = a.SkillLevelID  
          ,[LastUsed]  = a.LastUsed  
          ,[YearsUsed] = a.YearsUsed  
        FROM @SkillTxn a  
         WHERE a.SkillDetailID <> 0  AND a.SkillDetailID IS NOT NULL  
          AND a.SkillDetailID = SkillDetail.SkillDetailID  
          AND (a.SkillID IS NOT NULL OR a.SkillID<>0)  
        --End of Skill  
       END   
             
    SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 17)    
    END TRY  
    BEGIN CATCH  
        -- Handle errors using the error handling procedure  
         
             --EXEC uspErrorHandling;  
             SELECT *  
             FROM DBO.UDF_GetSPStatusAndMessage(0, 165);  
        
    END CATCH;  
  
    SET NOCOUNT OFF;  
   
END

GO

