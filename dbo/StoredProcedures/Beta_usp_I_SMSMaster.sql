    
    
        
CREATE   PROCEDURE [dbo].[Beta_usp_I_SMSMaster]         
/*        
 Author: Haresh Kyada        
 Created date: 11/15/2018        
 Description: Manipulation of SMSMaster Table.         
    ---Select LEN('Download Rangam Talent Network to find & apply for jobs near you and track the status of your application: https://www.rangam.com/Home/DownloadApp')        
        
 Srno   ModifiedOn    ModifiedBy  Comments      
 1.    @9-Jan-2025    Brijesh Dixit  Removing spaces from the mobile no.      
 2.    18-Apr-2025   Vaibhavi Raval Removing app links - Asked by KB    
 3.  11-July-2025 Shailesh Desai Comment below line GOTO DoMarketingSMS where duplicate entry add with same SMS Body.  
*/        
@SMSID INT = 0        
,@SMSStatus INT = 0        
,@SentDateTime DATETIME = NULL        
,@SMSBody VARCHAR(350) = ''        
,@SMSNumber VARCHAR(15) = ''        
,@CandidateID INT = 0        
,@RequirementID INT = 0        
,@UserID INT = 0        
,@ActionID INT = 0        
,@CompanyID TINYINT=0        
AS        
BEGIN        
 BEGIN TRY          
  SET NOCOUNT ON        
   Declare @CountryCode INT = 1, @IsMarketingSMSDone  bit = 0;        
   DECLARE @Number Varchar(15)        
   SET @Number = CASE WHEN LEN(@SMSNumber) = 11 THEN SUBSTRING(@SMSNumber,2,11) ELSE @SMSNumber END        
        
   SET @Number = Replace(@SMSNumber,'-',''); -- Added By Shailesh Desai ON 27 FEB 2024 for this fullfill below if Condition Length One        
               
 SET @SMSNumber = REPLACE(@SMSNumber, ' ', '');      
 SET @Number = REPLACE(@Number, ' ', '');      
   DoMarketingSMS:        
  IF(LEN(@Number)=10) AND ISNULL(@SMSBody,'') <> '' -- Sweta Rana - 11/17/2021 -Added Condition @SMSNumber<>'1' ,  when SMSNumber =1 Then SMS Stops Sending        
  BEGIN          
        
   INSERT INTO [SMSMaster] (        
    SMSBody        
    ,SMSNumber        
    ,SMSDateTime        
    ,SMSStatus        
    ,IsSMSReceiveOrSend        
    ,CandidateID        
    ,RequirementID        
    ,UserID        
    ,ActionID        
    ,CompanyID        
    )        
   VALUES (        
    @SMSBody        
    ,CONCAT(@CountryCode,Replace(@SMSNumber,'-',''))        
    ,GETDATE()        
    ,@SMSStatus        
    ,1        
    ,@CandidateID        
    ,@RequirementID        
    ,@UserID        
    ,@ActionID        
    ,@CompanyID        
   )         
           
   IF @IsMarketingSMSDone = 0 and (PATINDEX('%taking time off%',@SMSBody) = 0 OR PATINDEX('%is delayed%',@SMSBody) = 0)        
    BEGIN        
       IF NOT EXISTS(Select 1 from CandidateFlag WITH(NOLOCK) Where CandidateID = @CandidateID and FlagID in (2,11))        
        AND NOT EXISTS(Select 1 from CandidateTokenTxn WITH(NOLOCK) Where CandidateID = @CandidateID)        
        AND NOT EXISTS(Select 1 from [SMSMaster] WITH(NOLOCK) Where CandidateID = @CandidateID and SMSDateTime >= DATEADD(day,-31,getdate()) and PATINDEX('Download Rangam Talent Network to find%', SMSBody) >= 1)        
       BEGIN        
        Set @IsMarketingSMSDone = 1;        
        --Set @SMSBody = 'Download Rangam Talent Network to find & apply for jobs near you and track the status of your application: https://careers.rangam.com/Home/DownloadApp'        
        --GOTO DoMarketingSMS;        
       END         
   END        
  END        
  SET NOCOUNT OFF        
 END TRY        
        
 BEGIN CATCH        
  EXEC uspErrorHandling        
 END CATCH;        
END

GO

