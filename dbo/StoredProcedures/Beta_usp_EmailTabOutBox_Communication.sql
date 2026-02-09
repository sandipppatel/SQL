
CREATE PROCEDURE [Beta_usp_EmailTabOutBox_Communication]

/*
	Author		:	Sweta Rana 
	Created date:	15-11-2018
	Description	:	Retrive the Emails
	EmailFolderID :  43 => Inbox 44 => Archive    1  => Talent Matched    3  => Resume Zapper    45 => Spam  46 => Delete  48 => Miscellaneous  21 => Delivery Failure
					FromEmailID    1  => staffing@rangam.com    17 => staffing@sourcepros.com      
					
 	Parameters	:	EXEC	 [dbo].[Beta_usp_EmailTabOutBox_Communication] 
						
						@PageNo  = 1,  
						@PageSize  = 20,
						@EmailFolderID  = 47,
						@FromEmailID=1,
						@CompanyID =1,
						@ClientID=0,
						@IsArchive=1
*/

@PageNo        INT = 1,
@PageSize      INT = 20,
@EmailFolderID INT = 47,
@CompanyID     INT = 1,
@FromEmailID   INT = 0,
@ClientID      INT = 0,
@IsArchive     BIT = 1,
@SearchIn INT = 0,
@SearchInFolder INT = 0,
@SearchText nvarchar(2000) = '""'
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT,@SCNT int = 0;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;

			 CREATE TABLE #SearchEmailSend (EmailToCandidateID int) 			
			 IF(@IsArchive = 1)
			  BEGIN
				IF(@FromEmailID IS NOT NULL AND @FromEmailID <> 0)
				 INSERT into #SearchEmailSend
					Select EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
						WHERE EC.FromEmailID = @FromEmailID 
					UNION ALL
					Select EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
						WHERE EC.FromEmailID = @FromEmailID 
					SET @SCNT = @SCNT + 1 

				 BEGIN
						;WITH CTE as  
			(  
				SELECT  row_number() over(partition by EmailToCandidateID Order by  EmailToCandidateID) RN, EmailToCandidateID  
				FROM #SearchEmailSend  
			)  
			SELECT EC.EmailToCandidateID   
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

			FROM CTE    
			INNER JOIN  EmailToCandidate EC WITH(NOLOCK) on CTE.EmailToCandidateID = EC.EmailToCandidateID  
			INNER JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=EC.FromEmailID  
			INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=EC.UserID  
			LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=EC.RequirementID    
			WHERE CTE.RN = @SCNT  

			UNION ALL

			SELECT EC.EmailToCandidateID   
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

			FROM CTE    
			INNER JOIN  ArchiveDBData.Sourcepros.EmailToCandidate EC WITH(NOLOCK) on CTE.EmailToCandidateID = EC.EmailToCandidateID  
			INNER JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=EC.FromEmailID  
			INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=EC.UserID  
			LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=EC.RequirementID    
			WHERE CTE.RN = @SCNT  

		   ORDER BY EmailSentDate  desc  
		   OFFSET @FirstRec Rows  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE); 
				END
				END
			IF(@IsArchive = 0)
			BEGIN
				IF(@FromEmailID IS NOT NULL AND @FromEmailID <> 0)
					INSERT into #SearchEmailSend
					Select EmailToCandidateID  FROM EmailToCandidate EC WITH(NOLOCK)  
						WHERE EC.FromEmailID = @FromEmailID 
					SET @SCNT = @SCNT + 1 

				 BEGIN
						;WITH CTE as  
			(  
				SELECT  row_number() over(partition by EmailToCandidateID Order by  EmailToCandidateID) RN, EmailToCandidateID  
				FROM #SearchEmailSend  
			)  
			SELECT EC.EmailToCandidateID   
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

			FROM CTE    
			INNER JOIN  EmailToCandidate EC WITH(NOLOCK) on CTE.EmailToCandidateID = EC.EmailToCandidateID  
			INNER JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=EC.FromEmailID  
			INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=EC.UserID  
			LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=EC.RequirementID    
			WHERE CTE.RN = @SCNT  
			
		   ORDER BY EmailSentDate  desc  
		   OFFSET @FirstRec Rows  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE); 
				END
				
			END


			  

END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

