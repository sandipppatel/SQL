CREATE PROCEDURE [Usp_EmailSend_All]  
/*  
 Author			: Nikita  
 Updated ON		: 19/08/2015  
 Description	: Filter the Send Email  

Exec [Usp_EmailSend_All]  
  @PageNo  = 1  
 ,@PageSize  = 1000  
 ,@FromEmailID  = 17  
 ,@SearchString  = '"NETWORK Adm*" '  
 ,@Sender  = '"*@rangam.com"'  
 ,@MessageBody  =NULL  
 ,@Subject =null--'"*RCI-VBC*"'  
 ,@FromDate  = null---- '2013-03-01 00:00:00'  
 ,@ToDate  =NULL ----------- '2013-03-30 00:00:00'  
 ,@SearchIn  = 1  
 ,@ClientID  = 0  
*/    
    
  @PageNo INT = 1  
 ,@PageSize INT = 20  
 ,@FromEmailID int = 1  
 ,@SearchString NVARCHAR(2000) = null--'"NETWORK Adm*" '  
 ,@Sender NVARCHAR(2000) = null--'ccampb01@gmail.com'  
 ,@MessageBody NVARCHAR(2000) =NULL  
 ,@Subject NVARCHAR(2000) =null--'"*RCI-VBC*"'  
 ,@FromDate DATETIME =  null  
 ,@ToDate DATETIME = null  
 ,@SearchIn INT = 0  
 ,@ClientID INT = 0  
 ,@RoleID INT=0
 ,@UserID int=0
  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON      
   
       
 DECLARE @FirstRec INT, @SCNT int = 0, @IsDateWiseSearch bit = 0  
 SELECT @FirstRec = (@PageNo - 1) * @PageSize  
 Create Table #SearchEmailSend (EmailToCandidateID int)  
    
   
   
   
  IF (@ToDate IS NULL or @ToDate = '') and (@FromDate IS not NULL or @FromDate <> '')  
  BEGIN  
   SET @ToDate = GETDATE()  
  END  
    
  IF (@FromDate IS NULL or @FromDate = '') and (@ToDate IS  not NULL or @ToDate <> '')   
  BEGIN   
   SET @FromDate = dateadd(year, -5, GETDATE())  
  END  
    
  IF (@FromDate IS not NULL and @FromDate <> '') and (@ToDate IS  not NULL and @ToDate <> '')   
  BEGIN   
   set @IsDateWiseSearch = 1  
  END  
    
  --------------  Basic Search -----------------------  
  --Print 'Basic Search '  
		--Select  @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString)
  
	  if (@SearchString is not null and @SearchString <> '') and (@SearchIn is null or @SearchIn <> 1)  
			BEGIN  
			   Insert into #SearchEmailSend  
				Select  EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
					where CONTAINS((EmailBody, emailsubject, emailto), @SearchString)  
			set @SCNT = @SCNT + 1  
			END       
	  ELSE if (@SearchString is not null and @SearchString <> '') and (@SearchIn is not null and @SearchIn = 1)  
		 BEGIN  
			   Insert into #SearchEmailSend  
				Select distinct EC.EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
					INNER JOIN EmailToCandidateAttachment ECA WITH(NOLOCK) ON ECA.EmailToCandidateID = EC.EmailToCandidateID  
				Where CONTAINS((AttachedDocument,AttachmentName), @SearchString)   
		 set @SCNT = @SCNT + 1  
		 END       
    
    
  
  --------------Advance Search ----------------------------------   
  ---------  Email Sent filtered by EmailSentDate ----------------  
  if (@IsDateWiseSearch = 1)  
	BEGIN  
  	   Insert into #SearchEmailSend  
		  SELECT DISTINCT EC.EmailToCandidateID  
		   FROM EmailToCandidate EC WITH (NOLOCK)  
			  WHERE Convert(date,EC.EmailSentDate) between Convert(date,@FromDate) and convert(date,@ToDate)  
	 set @SCNT = @SCNT + 1  
     END      
    
  ------------- Advance Search by EMail Body-----------------------  
  if (@MessageBody is not null and @MessageBody <> '')  
		BEGIN  
			Insert into #SearchEmailSend  
			Select EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
				where CONTAINS(EmailBody, @MessageBody)  
         set @SCNT = @SCNT + 1  
		END       
  --print str(@SCNT)  
       
  -------------- Advance Search by Sender Emailid-----------------------  
  if (@Sender is not null and @Sender <> '')  
		BEGIN  
			Insert into #SearchEmailSend  
			Select EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
				where CONTAINS(EmailTo, @Sender)  
         set @SCNT = @SCNT + 1  
		END       
        
  -------------- Advance Search by Subject of Email -----------------------  
  if (@Subject is not null and @Subject <> '')  
		BEGIN  
			Insert into #SearchEmailSend  
			Select  EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
				where CONTAINS(EmailSubject, @Subject)  
		set @SCNT = @SCNT + 1  
		END   
  
  
  --Client Wise     
	IF (@ClientID is not null and @ClientID > 0)  
		BEGIN  
			Insert into #SearchEmailSend  
			Select EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
				Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = EC.RequirementID  
			WHERE RM.ClientID = @ClientID
		set @SCNT = @SCNT + 1  
		END    
     ELSE
		 BEGIN 
			IF(@RoleID=10 AND @UserID<>0 )
				BEGIN
					Insert into #SearchEmailSend  
						Select EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
							WHERE EC.UserID = @UserID
				set @SCNT = @SCNT + 1  
				END
			ELSE IF (@FromEmailID is not null and @FromEmailID > 0)
				BEGIN  
				   Insert into #SearchEmailSend  
					Select EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
						WHERE EC.FromEmailID = @FromEmailID 
				set @SCNT = @SCNT + 1  
				END 
			END         
  --Print 'Start Email Search...'  
  
  print str(@SCNT)  
  if @SCNT <= 0  
		BEGIN  
		  ;with CTE as  
			(  
				Select  row_number() over(partition by EmailToCandidateID Order by  EmailToCandidateID) RN, EmailToCandidateID  
				from #SearchEmailSend  
			)  
			Select EC.EmailToCandidateID   
			   ,EC.EmailTo  
			   ,EC.EmailSubject  
			   ,FEM.Email  
			   --,EC.EmailSentDate  
				,FORMAT(EC.EmailSentDate,'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
			   ,UM.DisplayUserName AS SentBy  
			   ,RM.RequirementCode  
				,RM.RequirementID       
			   ,count(0) OVER () AS TotalCount         
      			,IsAttachementExist =  CASE WHEN (SELECT
								Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailToCandidateID = EC.EmailToCandidateID) > 1 THEN 1 ELSE 0 END

			From CTE    
			Inner join  EmailToCandidate EC WITH(NOLOCK) on CTE.EmailToCandidateID = EC.EmailToCandidateID  
			Inner JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=EC.FromEmailID  
			Inner JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=EC.UserID  
			left join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=EC.RequirementID    
			Where CTE.RN = @SCNT  
		   Order by EC.EmailSentDate  desc  
		   OFFSET @FirstRec Rows  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE); 
		END    
  ELSE   
		BEGIN    
			Print 'Email Mail Logic...'  
			;with CTE as  
			(  
			 Select  row_number() over(partition by EmailToCandidateID Order by  EmailToCandidateID) RN, EmailToCandidateID  
			from #SearchEmailSend  
			)  
			Select EC.EmailToCandidateID   
			   ,EC.EmailTo  
			   ,EC.EmailSubject  
			   ,FEM.Email  
			   --,EC.EmailSentDate  
				,FORMAT(EC.EmailSentDate,'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
			   ,UM.DisplayUserName AS SentBy  
			   ,RM.RequirementCode  
				,RM.RequirementID       
			   ,count(0) OVER () AS TotalCount         
            	,IsAttachementExist =  CASE WHEN (SELECT
								Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailToCandidateID = EC.EmailToCandidateID) > 1 THEN 1 ELSE 0 END
			From CTE    
			Inner join  EmailToCandidate EC WITH(NOLOCK) on CTE.EmailToCandidateID = EC.EmailToCandidateID  
			Inner JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=EC.FromEmailID  
			Inner JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=EC.UserID  
			left join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=EC.RequirementID    
			Where CTE.RN = @SCNT  
		   Order by EC.EmailSentDate  desc  
		   OFFSET @FirstRec Rows  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE);  
		END  
      
  
    
	  IF OBJECT_ID('tempdb..#SearchEmailSend') IS NOT NULL  
	  BEGIN  
	   drop Table  #SearchEmailSend  
	  END        
     
   
     
    
 SET NOCOUNT OFF  
  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

