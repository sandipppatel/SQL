
CREATE PROCEDURE [usp_RTN_IU_CandidateSearchHistory]  
-- =============================================  
-- Author  : Sandip Patel.  
-- Create date : 11-12-2017   
-- Description : Insert/update CandidateSearchHistory  
-- =============================================  
-- Add the parameters for the stored procedure here   
--Revised - 26 April 2023 - Chaanged input parameter @CityIDs,@StateIDs,@ZipCode to VARCHAR(200) to pass delimeter seperated values  and Added input parameter @countryid and related code --toseef   
   
--  
--DECLARE      
@CandidateID int =  0    ---1241107  
,@SearchKeywords varchar(500) =NULL   ----N'SQL,JAVA,DOTNET,SERVICE,Analyst'  
,@DeviceID varchar(1) = NULL     ---'A'  
,@Zipcode VARCHAR(2000)=NULL--int = 0  
,@Miles int = 10  
,@Cities VARCHAR(MAX)=NULL--varchar(50) = ''  
,@States VARCHAR(MAX)=NULL--varchar(50) = ''  
,@countryid INT =1  
 AS  
     BEGIN  
         BEGIN TRY  
             ---SET NOCOUNT ON added to prevent extra result sets from  
             SET NOCOUNT ON;  
     DECLARE @ID INT = 0;    
     SET ANSI_NULLS OFF;  
       
     IF  @Zipcode = ''  
    BEGIN  
    SET @Zipcode = NULL  
    END  
  
     IF @SearchKeywords = '' or @SearchKeywords is null  
    BEGIN   
    Set @SearchKeywords = null  
    END    
       
     --Select @zipcode, @SearchKeywords  
       
    -- IF @zipcode is null and @SearchKeywords is null  
    --BEGIN  
    --RETURN ;  
    --END   
  
             IF(@CandidateID > 0  
                OR @CandidateID IS NOT NULL)  
                 BEGIN ----------  Insert record  
   
     
        INSERT INTO [dbo].[CandidateSearchHistory]  
       ([CandidateID]  
       ,[SearchKeywords]  
       ,[NoOfTimeSearch]  
       ,[SearchedOn]  
       ,[DeviceID]  
       ,[Zipcode]  
       ,[Miles]  
       ,[Cities]  
       ,[States]  
       ,[CountryID])  
      
         SELECT DISTINCT @CandidateID  
       ,LTRIM(RTRIM(@SearchKeywords))  
       ,1  
       ,GETDATE()  
       ,@DeviceID  
       ,@Zipcode  
       ,@Miles  
       ,@Cities  
       ,@States   
       ,@countryid  
  
  
        
                 END  
  
     SET NOCOUNT OFF;  
     SET ANSI_NULLS ON;  
  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

