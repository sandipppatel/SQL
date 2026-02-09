CREATE PROCEDURE [usp_Candidate_NotRehireable] 
/*
Author		:	Nehal & Haresh & Nikita
Updated ON.	:	20/08/2015
Description :	Insert/update Candidate Not Rehireable Details
Parameter	:	Exec [dbo].[usp_Candidate_NotRehireable]
				 @CandidateID = 285989,
				@ClientIDs = N'1,31,180', 
				@Comment = N'Not rehireable at Horizon BCBS.',
				@Flag =1
				)

exec  [dbo].[usp_Candidate_NotRehireable]
				 @CandidateID =799185,@Flag =2

*/
		(@CandidateID INT = 0
		,@ClientIDs VARCHAR(MAX) = NULL
		,@Comment varchar(500)=''
		,@Flag int=0)--1=insert/update/delete,2-get All NotRehireable by Candidate id
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
	if(@Flag=1)
	begin
		DECLARE @min INT=0
		DECLARE @max INT=0
		DECLARE @ClientID INT
		DECLARE @CandidateNotRehireableID INT=0
		DECLARE @tblClients TABLE
        (
          rowId INT,
          ClientID INT
        )

		if(@ClientIDs is not null and @ClientIDs!='')
		begin
		INSERT INTO @tblClients
		SELECT *
		FROM DelimitedSplit8K(@ClientIDs, ',')

		 SELECT @min = MIN(rowid), @max = MAX(rowid)
		FROM @tblClients
		end

   
		--SELECT @max = MAX(rowid)
    --FROM @tblClients
	

	--Insert Data in candidateNotRehireable
		
		 IF NOT EXISTS
          (
            SELECT *
            FROM CandidateNotRehireable WITH(NOLOCK)
            WHERE CandidateID= @CandidateID
          )
          BEGIN
            INSERT INTO CandidateNotRehireable
                (
                  CandidateID,
                  Comment
                )
            SELECT @CandidateID,
                   @Comment
          END

	else
		  BEGIN
            Update  CandidateNotRehireable              
            SET Comment=@Comment
			where CandidateID=@CandidateID
          END
		

		set @CandidateNotRehireableID= (Select top 1 CandidateNotRehireableID 
							from CandidateNotRehireable WITH(NOLOCK)
								 where CandidateID=@CandidateID)

		

		DELETE FROM CandidateNotRehireableTxn
    WHERE CandidateNotRehireableID= @CandidateNotRehireableID
      AND ClientID NOT IN
      (
        SELECT ClientID
        FROM @tblClients
      )


		if(@max!=0 )
	begin
    WHILE (@min <= @max)
      BEGIN
        SELECT @ClientID = ClientID
        FROM @tblClients
        WHERE rowId = @min

        IF NOT EXISTS
          (
            SELECT *
            FROM CandidateNotRehireableTxn WITH(NOLOCK)
            WHERE CandidateNotRehireableID= @CandidateNotRehireableID
			and ClientID=@ClientID
          )
          BEGIN
            INSERT INTO CandidateNotRehireableTxn
                (
                  ClientID,
                  CandidateNotRehireableID,
                NotRehireableDate
                )
            SELECT @ClientID,
                   @CandidateNotRehireableID,
				   GETDATE()
          END
		  else
		  BEGIN
            Update  CandidateNotRehireableTxn
                set NotRehireableDate= GETDATE()
				where CandidateNotRehireableID= @CandidateNotRehireableID
			and ClientID=@ClientID
          END

        SET @min = @min + 1
      END
	  END
	   SELECT 0 AS SUCCESS
	  end
	  else if(@Flag=2)
	  begin
		Select(isnull((select cnr.Comment
					  ,cm.CandidateID
					  ,ISNULL(nullif(CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' ')),''),'')AS CandidateName			
					  ,cm.Email 
					  ,STUFF((SELECT ', ' + CAST(ClientID AS VARCHAR(10)) [text()]
								FROM CandidateNotRehireableTxn cnrtxn
							  WHERE CandidateNotRehireableID = cnr.CandidateNotRehireableID
									FOR XML PATH(''), TYPE)
							.value('.','NVARCHAR(MAX)'),1,2,' ') as 'SubContractor'
			from CandidateMaster CM with (nolock)
			 left outer join CandidateNotRehireable cnr with (nolock) on cm.CandidateID=cnr.CandidateID
			where CM.CandidateID=@CandidateID 
			for xml PATH('CandidateNotRehireableModel'), type),'')
			)for xml PATH('')
	  end

   
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

