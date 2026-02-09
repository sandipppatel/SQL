CREATE PROCEDURE [Beta_usp_IU_RequirementMarketingNote]  
-- =============================================  
 -- Author:HARESH KYADA  
 -- Create date: 11/10/2017  
 -- Description: Insert/update RequirementMarketingNote  
 -- Parameters : Exec [usp_IU_RequirementMarketingNote] null,28316   
-- =============================================  
-- Add the parameters for the stored procedure here    
@CompanyID TINYINT=0  
,@RequirementID INT = 0  
,@RequirementMarketingNoteText NVARCHAR(MAX) = NULL  
,@RequirementUpdateClientText  VARCHAR(MAX) = null  
,@OverWriteKeywords VARCHAR(MAX)=NULL   
,@ViewID INT=NULL  
,@CreatedOrModifiedBy INT=0  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
   
 --add/update RequirementUpdateClient  
 --this section is move from marketing note to details tabs  
 --EXEC Beta_Usp_IU_RequirementUpdateClient @CompanyID   
 -- ,@RequirementID  
 -- ,@RequirementUpdateClientText  
   
  
 IF (@RequirementMarketingNoteText IS NOT NULL AND @RequirementMarketingNoteText <> '') 
 BEGIN
	DECLARE @CountryID INT , @ShowRate BIT;
SET @CountryID = (SELECT CountryID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementID = @RequirementID);
	  SET @RequirementMarketingNoteText = dbo.UDF_UpdateActualCurrencySymbols(
                @RequirementMarketingNoteText,
                @CountryID,
                1
            );
  BEGIN  
   IF NOT EXISTS (SELECT 1 FROM RequirementMarketingNote  WITH (NOLOCK) WHERE RequirementID = @RequirementID AND CompanyID=@CompanyID) 
   
     BEGIN  
     INSERT INTO  RequirementMarketingNote (RequirementMarketingNoteText,RequirementID,ViewID,CompanyID)  
     VALUES (@RequirementMarketingNoteText,@RequirementID,@ViewID,@CompanyID)  
    END  
   ELSE  
    BEGIN  
     UPDATE RequirementMarketingNote  SET RequirementMarketingNoteText = @RequirementMarketingNoteText        
      ,ViewID=@ViewID  
      WHERE RequirementID = @RequirementID and CompanyID=@CompanyID    
    END  
  END
  END
 ELSE  
  BEGIN  
   DELETE FROM RequirementMarketingNote  WHERE RequirementID = @RequirementID  AND CompanyID=@CompanyID  
  END  
   
 --overwrite keywords log  
 IF(@OverWriteKeywords IS NOT NULL OR @OverWriteKeywords<>'')  
  BEGIN  
   INSERT INTO RequirementJobDescOverWriteKeywords(RequirementID,OverWriteKeyword,UserID,AllowedDate,TextType,CompanyID)  
   VALUES(@RequirementID,@OverWriteKeywords,@CreatedOrModifiedBy,GETDATE(),2,@CompanyID)  
  END  
 --end of log  
  DECLARE @ARTIE INT= 0  
   SELECT @ARTIE = Keyvalue from Appconfig where KeyText = 'AssessmentWithARTIE'  
   IF @ARTIE = 1  
   BEGIN  
    EXEC dbo.USP_ML_I_AssessmentWithEmail @RequirementID  
   END  
   IF @ARTIE = 2  
   BEGIN  
    EXEC dbo.USP_ML_I_AssessmentWithEmail2 @RequirementID  
   END  
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

