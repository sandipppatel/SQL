
CREATE PROCEDURE [dbo].[Usp_IU_Assessment]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 11-01-2015
-- Description	: Insert EmailToCandidate FROM ASSESMENT 
-- Parameters	: Exec [Usp_IU_Assessment] 0,'sandippatel@rangam.com','test','test',1,12452,11254,23
-- =============================================
-- Add the parameters for the stored procedure here		
       @FromEmailID INT=0
      ,@EmailTo VARCHAR(MAX)=NULL
      ,@EmailSubject VARCHAR(MAX)=NULL
      ,@EmailBody VARCHAR(MAX)=NULL
      ,@EmailSentTypeID INT=0
      ,@CandidateIDs VARCHAR(MAX)=NULL
      ,@RequirementID INT=0
      ,@UserID INT=0
	  
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	DECLARE @EmailToCandidateID INT=0
	DECLARE @CandidateID INT=NULL
	DECLARE @min INT
    DECLARE @max INT
    DECLARE @tblCandidate TABLE(rowId INT identity,CandidateID INT)

	DECLARE @UName VARCHAR(50),@UEmail VARCHAR(255),@UExt VARCHAR(5),@UWorkPhone VARCHAR(15)
		SELECT @UName=DisplayUserName,@UExt=Extension,@UWorkPhone=WorkPhone
		FROM UserMaster UM WITH(NOLOCK)
			WHERE um.UserID=@UserID

	BEGIN TRAN
	
		
		INSERT INTO @tblCandidate
			select  cm.CandidateID
				from CandidateMaster cm 
				inner join dbo.Split(@Emailto,';') s 
					on s.data=cm.Email
				inner join dbo.DelimitedSplit8K(@CandidateIDs,';') cid
					on cid.Item=cm.CandidateID
			--SELECT *
			--	FROM DelimitedSplit8K(@CandidateIDs, ';')
			--	where item <>''


		--CHECK CADNIDATEID IS CANDIDATE UNSCUBSCIBE OR BLACKLISTED OR NOT HIRIBLE
		DECLARE @EmailToRemoveUnsubscribe VARCHAR(max)
		
		--ADD LAST CHAR SEMICOLON BY DEFAULT REMOVE LAST EMAIL IF UNSUBSCRIBE OR BLACK LISTED
		SET @EmailToRemoveUnsubscribe=@EmailTo +';'
		

		SELECT  @EmailToRemoveUnsubscribe=REPLACE(@EmailToRemoveUnsubscribe,cm.Email+';','') 
			FROM CandidateMaster CM With(NOLOCK) 
			INNER JOIN @tblCandidate TC
			ON CM.CandidateID = TC.CandidateID
			and cm.CandidateID in 
			(SELECT CandidateID FROM vw_FlagCandidateList)
		
		--REMOVE LAST SEMICOLON ADDED PREVIOUS BY DEFAULT		
		SET @EmailToRemoveUnsubscribe=CASE WHEN right(RTRIM(@EmailToRemoveUnsubscribe),1) = ';' THEN
							SUBSTRING(RTRIM(@EmailToRemoveUnsubscribe),1,LEN(RTRIM(@EmailToRemoveUnsubscribe))-1)
						ELSE 
							@EmailToRemoveUnsubscribe 
						END 

		SET @EmailTo=RTRIM(LTRIM(@EmailToRemoveUnsubscribe))

		DELETE FROM @tblCandidate  WHERE  CandidateID in 
			(SELECT CandidateID FROM vw_FlagCandidateList)
		
		select @UEmail=Email from FromEmailMaster WITH(NOLOCK) WHERE FromEmailID=@FromEmailID
		SET @EmailBody= REPLACE(REPLACE
				(REPLACE
					(REPLACE(@EmailBody,'#UserName#',isnull(@UName,''))
						,'#UserEmail#',isnull(@UEmail,''))
						,'#UserDirectPhone#',CASE WHEN @UWorkPhone IS NOT NULL AND @UWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UWorkPhone ELSE '' END)
						,'#ExtNo#',isnull(@UExt,''))

		INSERT INTO [dbo].[EmailToCandidate]
          ( 
              [FromEmailID]
			 ,[EmailTo]
			 ,[EmailSubject]
			 ,[EmailBody]
			 ,[EmailSentDate]
			 ,[EmailSentTypeID]
			 ,[RequirementID]
			 ,[UserID] 
          )  
		 VALUES 
          (            
		     @FromEmailID 
		    ,@EmailTo 
		    ,@EmailSubject 
		    ,@EmailBody 
		    ,GETDATE()
		    ,@EmailSentTypeID 
		    ,@RequirementID 
		    ,@UserID
          ) 
		Set  @EmailToCandidateID =  IDENT_CURRENT('EmailToCandidate') 

		--COMMENTED BY HARESH	
		----update EmailToCandidate set  EmailBody= EmailBody + '<img src="http://www.sourcepros.com/Acknowledge/OpenMailCount?id='+rtrim(ltrim(str(@EmailToCandidateID)))+'" alt="-" height="1" width="1" />'
		----	where EmailToCandidateID = @EmailToCandidateID

			IF (@EmailToCandidateID<> 0 OR @EmailToCandidateID IS NOT NULL)
				BEGIN
						SELECT @min = MIN(rowid), @max = MAX(rowid)
						FROM @tblCandidate

					WHILE (@min <= @max)
						BEGIN
								SELECT @CandidateID  = CandidateID 
								FROM @tblCandidate
								WHERE rowId = @min
						
								IF(@CandidateID<>0)
									BEGIN
										INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID)  
											VALUES (@EmailToCandidateID,@CandidateID) 		
									END
								SET @CandidateID=0
							SET @min = @min + 1
						END 
				EXEC usp_IU_Replica_EmailToCandidate @EmailToCandidateID
			END
		COMMIT TRAN
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

