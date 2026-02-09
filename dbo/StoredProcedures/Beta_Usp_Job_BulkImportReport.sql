CREATE PROCEDURE [Beta_Usp_Job_BulkImportReport]	
/*
	Author		: Sandip Patel
	Create date	: 04-Mar-2024
	Description	: [Beta_Usp_Job_BulkImportReport]
	Parameters	: //Will provide you param soon	
	----------------------------------------------------
	Changed History
	-----------------------------------------------------
	SrNo		Changed date		Chaanged By			Desc
 
*/
AS
BEGIN
	BEGIN TRY
        SET NOCOUNT ON;

		---------------------Start Email Generate -------------------------------------
		---- 
		DECLARE @SubjectLine VARCHAR(100)= '', @MarketingBody VARCHAR(MAX)= '', @FromEmailID INT= 0;
        DECLARE @UName VARCHAR(50), @FromEmail VARCHAR(255), @CandidateEmailTo VARCHAR(255), @EmailToCandidateID INT  = 0, @TableStyle VARCHAR(max),
		@SQLQuery varchar(30);

		-----------------------------------------------------------------------------------------------------------------------------------
		-----------Candidate Profile list for Portal Updation.-----------------------------------------------------------------------------------
		IF (DATENAME(DW,Getdate()) ='Friday') OR (DATENAME(DW,Getdate()) ='Wednesday')
		BEGIN
			IF OBJECT_ID('Tempdb..#Portallist') IS NOT NULL 
			BEGIN
				DROP TABLE #Portallist;
			END

			SELECT ROW_NUMBER() OVER(ORDER BY CT.CandidateID) SrNo,
					CM.Firstname as [First Name], CM.LastName as [Last Name],
					ERM.EmailFrom AS [Email From]
					,ERM.EmailSubject AS [Email Subject],
					CT.CreatedDate AS [Profile Create Date]
				  INTO #Portallist
				FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
				INNER JOIN EmailReceiveFromSvcAttachment EA WITH (NOLOCK)
				  ON EA.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				INNER JOIN CreatedProfilesTxn CT WITH (NOLOCK)
				  ON CT.EmailReceiveFromSVCAttachmentID = EA.EmailReceiveFromSVCAttachmentID
				INNER JOIN Candidatemaster CM WITH(NOLOCK) ON CM.candidateid  = CT.candidateid
				WHERE ERM.Emailto = 'createprofilesp@rangam.com'
				AND CT.CandidateID in (SELECT candidateid from candidateportal with(nolock) where PortalNameID = 38)
 

			IF Exists (select 1 from #Portallist)
			BEGIN
				SELECT @MarketingBody = TemplateFile, @SubjectLine =  Convert(VARCHAR(100) ,TemplateTitle)
						FROM TemplateMaster TM WITH (NOLOCK)
							WHERE TM.TemplateID = 133  

				 DECLARE @columnslist NVARCHAR (1000) = ''
			    DECLARE @headerlist NVARCHAR (1000) = ''
			    DECLARE @restOfQuery NVARCHAR (2000) = ''
			    DECLARE @DynTSQL NVARCHAR (4000) = N''
			    DECLARE @FROMPOS INT
			 
				SET @SQLQuery  = 'Select * from #Portallist'
				SELECT @headerlist = '', @columnslist = '', @DynTSQL = '';

			   SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','
					 FROM 
					  sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)


			   SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','
			   FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)

			   SET @columnslist = left (@columnslist, Len (@columnslist) - 1) 
			   SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list
			   SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)
			   SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)
			   SET @columnslist = Replace (@columnslist, '),', ') as TD,')
			   SET @headerlist = Replace (@headerlist, '),', ') as th,')
			   SET @headerlist += ' as th'
			   SET @columnslist += ' as TD'
			   SET @DynTSQL = CONCAT (
					 'SELECT CONVERT(NVARCHAR(MAX), (SELECT   
					  (SELECT ' 
					   ,@headerlist
					   , ' '
					   ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','
					   ,' ( SELECT '
					   ,  @columnslist
						 ,' '
						 ,@restOfQuery
						,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',
						' FOR XML PATH (''''), ROOT (''table'')))'
					   )

			
			   -------Select @DynTSQL
			   DECLARE @Portaldt TABLE(RSLstr1 Varchar(max))
			
			   INSERT INTO @Portaldt(RSLstr1)
			   EXEC (@DynTSQL)


		  				SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((Select RSLstr1 FROM @Portaldt),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')
												,'<th>','<th style="padding: 10px 20px;">')
												,'<td>','<td style="padding: 10px 20px;">')
												,'<thead><tr>','<tbody><tr style="background: #eb4737;color: #fff;">')
						SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult#',@TableStyle)
				--Select RSLstr1 FROM @RSLQtr
			----------------------------------------------------------------------------------------------------------------
		 
							--SELECT 'Start for Email Process'
        
							--Select * from FromEmailMaster
							--Select @SubjectLine, @MarketingBody

							SET @SubjectLine = @SubjectLine 
							DECLARE @ReturnID1 INT  = 0
							EXEC [dbo].[Beta_usp_IU_EmailNotificationToUser] 
								@EmailTo	= 'karl@rangam.com',
								@EmailBCC	= 'sandippatel@rangam.com',
								@EmailCC	= 'deepali@rangam.com;kedarhukeri@rangam.com',
								--@EmailTo	= 'sandippatel@rangam.com'  ,
								--@EmailBCC	= NULL, 
								--@EmailCC	= NULL,

								@EmailSubject   = @SubjectLine,
								@EmailBody		= @MarketingBody,
								@FromEmailID	= 1,
								@SenderUserID	= 55,
								@CompanyID		= 1,
								@ID = @ReturnID1

							--SELECT @SubjectLine as SubjectLine, @MarketingBody as MarketingBody
							IF OBJECT_ID('Tempdb..#Portallist') IS NOT NULL 
							BEGIN
								DROP TABLE #Portallist;
							END	
			END
			ELSE
			BEGIN
					 
							DECLARE @ReturnID2 INT  = 0
							EXEC [dbo].[Beta_usp_IU_EmailNotificationToUser] 
								@EmailTo	= 'sandippatel@rangam.com' ,---- karl@rangam.com',
								--@EmailBCC	= 'sandippatel@rangam.com',
								@EmailCC	= 'deepali@rangam.com;kedarhukeri@rangam.com',
								--@EmailTo	= 'sandippatel@rangam.com'  ,
								--@EmailBCC	= NULL, 
								--@EmailCC	= NULL,

								@EmailSubject   = 'Bulk import Candidate Profiles',
								@EmailBody		= 'All the candidate profiles have been mapped to their existing portal sources and the data is up to date.',
								@FromEmailID	= 1,
								@SenderUserID	= 55,
								@CompanyID		= 1,
								@ID = @ReturnID2
			END
		END
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END;

GO

