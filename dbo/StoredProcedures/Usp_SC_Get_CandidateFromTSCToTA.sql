
   
 CREATE PROCEDURE [Usp_SC_Get_CandidateFromTSCToTA]  
/*      
-- =============================================      
-- Author:  Ravisha     
-- Create date: 18 Dec 2024      
-- Description: get candidate details from TSC  to Move candidate from TSC to SA Web API      
*/      
-- =============================================      
-- Add the parameters for the stored procedure here     
@IsExistInTA INT = 0,      
@WorkSpaceID   INT = 0,      
@LoggedInUserID INT = 0      
AS      
     BEGIN      
         -- SET NOCOUNT ON added to prevent extra result sets from      
         -- interfering with SELECT statements.      
         SET NOCOUNT ON;      
      
   BEGIN TRY      
        
         -- Insert statements for procedure here      
         IF(@IsExistInTA = 1)      
             BEGIN      
                 DECLARE @JRID INT, @RSkillId INT, @PlainPassword VARCHAR(100)=      
                 (      
                     SELECT [Password]      
                     FROM TheSpectrumCareers.dbo.WorkSpaceMaster W WITH (NOLOCK)      
                     WHERE W.WorkSpaceID = @WorkSpaceID      
                 );      
                 IF @PlainPassword IS NOT NULL      
                    AND @PlainPassword <> ''      
                     BEGIN        
                         SET @PlainPassword = NULL;      
                     END;      
                 DECLARE @ID INT= 0, @CID INT= 0, @MARRIAGESTATUSTYPEID INT= 0, @PortalNameID INT= 1, @PORTALRESUMEID VARCHAR(50)= NULL, @CreatedOrModifiedBy INT= 1, @FlagIDs VARCHAR(MAX)= NULL, @Comment VARCHAR(MAX)= NULL, @FirstName VARCHAR(50)= NULL,  
  
   
     @LastName VARCHAR(50)= NULL, @MiddleName VARCHAR(50)= NULL, @ContactNumber VARCHAR(100)= NULL, @Email VARCHAR(255)= NULL, @Address1 VARCHAR(100)= NULL, @Address2 VARCHAR(100)= NULL, @ZIPCode VARCHAR(12)= NULL, @CompID INT= 14, @ZipID INT = 0;      
     DECLARE @ResumeLabel VARCHAR(100) = NULL,   @ResumeContent VARBINARY(MAX) = NULL ,   
     @AllowedFiles VARCHAR(1000) = 'pdf, doc, docx, txt', @PasswordHashEncoded VARBINARY(128) = NULL,      
@Salt VARBINARY(32) = NULL;      
           
     -- insert into temp table for all extensions      
     DECLARE @AllowFileTable TABLE(ID INT IDENTITY,Ext VARCHAR(10))      
     INSERT INTO @AllowFileTable      
     SELECT RTRIM(LTRIM(data)) FROM dbo.Split(@AllowedFiles,',')      
      
                 --add/update CandidateMaster      
                 SELECT top 1
						W.FirstName,      
                        W.MiddleName,      
                        W.LastName,      
                        W.Email,      
                        WC.ContactNumber AS Mobile,      
                        WA.Address1,      
                        WA.Address2,      
                        ZM.ZIPCode,      
						ZM.ZIPCodeID,
						ResumeLabel = JR.JobSeekerResumeLabel,
						HTMLResumeContent = JR.JobSeekerResumeContent
      --@PasswordHashEncoded = w.PasswordHashEncoded,      
      --@Salt = w.Salt    
    FROM TheSpectrumCareers.dbo.WorkSpaceMaster w WITH (nolock)      
                      LEFT JOIN TheSpectrumCareers.dbo.WorkSpaceContact WC WITH (NOLOCk) ON WC.WorkSpaceID = W.WorkSpaceID      
                      LEFT JOIN TheSpectrumCareers.dbo.WorkSpaceAddress WA WITH (NOLOCk) ON W.WorkSpaceID = WA.WorkSpaceID      
                      LEFT JOIN TheSpectrumCareers.dbo.WorkSpaceZipCode WZ WITH (NOLOCk) ON W.WorkSpaceID = WZ.WorkSpaceID      
                      LEFT JOIN TheSpectrumCareers.dbo.ZIPCODEMASTER ZM WITH (NOLOCk) ON WZ.ZipCodeID = ZM.ZipCodeID      
					  JOIN TheSpectrumCareers.dbo.JobSeekerWorkSpace J WITH(NOLOCK) ON W.WorkSpaceID = J.WorkSpaceID
					LEFT JOIN TheSpectrumCareers.dbo.JobSeekerResume JR WITH(NOLOCK) ON JR.JobSeekerWorkSpaceID = J.JobSeekerWorkSpaceID       
					JOIN @AllowFileTable t ON PATINDEX('%'+t.Ext+'%', JR.JobSeekerResumeLabel) > 0 OR PATINDEX('%'+t.Ext+'%', JR.FileExtension) > 0      
					WHERE W.WorkSpaceID = @WorkSpaceID AND     
					   (((JR.JobSeekerResumeLabel IS NOT NULL AND JR.JobSeekerResumeLabel <> '') AND      
					   CHARINDEX('.',JR.JobSeekerResumeLabel) > 0 ) OR 
					   ((JR.JobSeekerResumeLabel IS NULL OR JR.JobSeekerResumeLabel = '') AND 1 = 1));

               
  
   SELECT PasswordHashEncoded = @PasswordHashEncoded,      
     Salt = @Salt     
         
                   
             END;      
    END TRY      
    BEGIN CATCH      
    EXEC uspErrorHandling      
     SELECT 0      
    END CATCH      
     END;

GO

