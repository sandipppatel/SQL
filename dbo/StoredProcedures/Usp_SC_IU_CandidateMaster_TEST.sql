CREATE PROCEDURE [Usp_SC_IU_CandidateMaster_TEST] 
 
-- =============================================  
-- Author  : Shilpa  
-- Create date : 03 JAN  2024  
-- Description : Insert or Update job seeker basic information  
  
-- =============================================  
@CandidateID INT=0  
,@FirstName VARCHAR(50)=NULL  
,@LastName VARCHAR(50)=NULL  
,@Email VARCHAR(255)=NULL   
AS  
BEGIN  
 SET NOCOUNT ON;      
    BEGIN TRY    
  DECLARE @ID INT=0  
  DECLARE @AddressID INT=0  
  
  
  
  IF(@CandidateID=0)  
   BEGIN   
    SELECT @CandidateID=CandidateID FROM CandidateMasterTest WITH(NOLOCK) WHERE Email=@Email  
   END  
   print (@CandidateID);
  IF(@CandidateID=0)  
   BEGIN  
    INSERT INTO CandidateMasterTest(FirstName  ,LastName   ,Email,CreatedDate ,ModifiedDate,ISRar,CandidateSourceMasterID)  
    VALUES(@FirstName  
,@LastName  
 ,@Email  
,GETDATE()  
,GETDATE()  
  ,1
  ,1
)  
    SET @CandidateID = IDENT_CURRENT('CandidateMasterTest');  
   print (@CandidateID);
    -- START: Candidate Code   
   DECLARE @FL CHAR(1)  
       ,@LL CHAR(1)  
       ,@Code VARCHAR(100);  
   DECLARE @L INT = 0;  
  
   IF @FirstName IS NOT NULL  
    AND @FirstName <> ''  
   BEGIN  
    SET @FL = UPPER((SELECT  
      SUBSTRING(RTRIM(LTRIM(@FirstName)), 0, 2))  
    );  
   END;  
   IF @LastName IS NOT NULL  
    AND @LastName <> ''  
   BEGIN  
    SET @LL = UPPER((SELECT  
      SUBSTRING(RTRIM(LTRIM(@LastName)), 0, 2))  
    );  
   END;  
  
   SET @L =  
   CASE  
    WHEN @CandidateID <> 0 THEN (SELECT  
       LEN(@CandidateID))  
    ELSE 0  
   END;  
  
   SET @Code = (SELECT  
     (@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));  
   IF EXISTS (SELECT  
      1  
     FROM CandidateMasterTest WITH (NOLOCK)  
     WHERE CandidateCode = @Code)  
   BEGIN  
    SET @Code = (SELECT  
      (@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));  
   END;  
   IF (SELECT  
      CandidateCode  
     FROM CandidateMasterTest WITH (NOLOCK)  
     WHERE CandidateID = @CandidateID)  
    IS NULL  
    OR (SELECT  
      CandidateCode  
     FROM CandidateMasterTest WITH (NOLOCK)  
     WHERE CandidateID = @CandidateID)  
    = ''  
   BEGIN  
  
    UPDATE [dbo].[CandidateMasterTest]  
    SET CandidateCode = @Code  
    WHERE CandidateID = @CandidateID;  
   END;  
   -- END: Candidate Code  
   END  
  ELSE  
   BEGIN  
    UPDATE CandidateMasterTest   
     SET FirstName=@FirstName  
     
     ,LastName=@LastName  
    
     ,ProfileUpdatedOn=GETDATE()  
    
     ,ProfileUpdateDateByCandidate=GETDATE()  
      
   
     ,ModifiedDate =GETDATE()  
    WHERE CandidateID=@CandidateID  
   END  
    
  
  SELECT @CandidateID  
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH;  
    SET NOCOUNT OFF;  
END;

GO

