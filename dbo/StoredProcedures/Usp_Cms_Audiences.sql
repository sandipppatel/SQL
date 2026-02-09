CREATE PROCEDURE [dbo].[Usp_Cms_Audiences]    
-- =============================================    
-- Author : Nehal T    
-- Create date : 5/7/2025    
-- Description : Insert Campaign Audiences    
-- =============================================    
@CampaignId INT=0  
,@Audiences Cms_AudienceType READONLY      
AS    
BEGIN    
 BEGIN TRY    
  -- SET NOCOUNT ON added to prevent extra result sets from    
  SET NOCOUNT ON;    
    
  DECLARE @ID INT=0    
      
  

  SELECT 
    ROW_NUMBER() OVER (ORDER BY CreatedAt) AS RowNum,
    *
	into #temp FROM 
    @Audiences;


	DECLARE @Min INT,@Max INT
	SELECT @Min=MIN(RowNum),@Max=MAX(RowNum) FROM #temp
	WHILE(@Min<=@Max)
		BEGIN
		   INSERT INTO [dbo].[Cms_CampaignAudience]    
			([FirstName]    
			,[LastName]    
			,[Email]    
			,[Phone]    
			,[Location]    
			,[Skills]    
			,[Source]    
			,[IsSubscribedEmail]    
			,[IsSubscribedSMS]    
			,[CreatedAt])    
			SELECT a.[FirstName]    
			 ,a.[LastName]    
			 ,a.[Email]    
			 ,a.[Phone]    
			 ,a.[Location]    
			 ,a.[Skills]    
			 ,a.[Source]    
			 ,a.[IsSubscribedEmail]    
			 ,a.[IsSubscribedSMS]    
			 ,a.[CreatedAt]    
			FROM #temp a WHERE RowNum=@Min 
			SET @ID=IDENT_CURRENT('Cms_CampaignAudience')
			IF(@CampaignId>0 AND @ID>0)  
				BEGIN  
					INSERT INTO Cms_Campaign_Audience_Map(CampaignId,AudienceId)  
					SELECT @CampaignId,@ID  
				END  
			
			SET @Min=@Min+1
		END    
		DROP Table #temp
     SELECT 1     
 END TRY    
 BEGIN CATCH    
  EXEC dbo.uspErrorHandling    
 END CATCH;    
END

GO

