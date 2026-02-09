

CREATE PROCEDURE[Usp_ML_IU_LAIScore_JobCollectionScore] 
-- =============================================
-- Author:		Sandip PAtel
-- Create date:	21 Apr 2021
-- Description:	INsert and update LAI Score from ML
-- Parameters: Exec dbo.[Usp_ML_IU_LAIScore_JobCollectionScore] 
-- =============================================
-- Add the parameters for the stored procedure here
@JobCollectionIDs VARCHAR(max) = '',
@LAIScores  VARCHAR(max) = '',
@SourceID INT  = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

		 DECLARE @JCIDs table(ID int , JCID INT)
		 Insert into @JCIDs(ID,JCID)
            Select *  from dbo.split(@JobCollectionIDs,',')
		  option ( MaxRecursion 0 );

		 DECLARE @LAIs table(ID int , LAI decimal(5,2))
		 Insert into @LAIs(ID, LAI)
            Select *  from dbo.split(@LAIScores,',')
		  option ( MaxRecursion 0 );


		Select a.JCID, b.LAI INTO #AAA from @JCIDs a inner join @LAIs b on a.ID = b.ID
		
		IF @SourceID = 1
		BEGIN

		update JobCollectionScore set LAI = #AAA.LAI , ScoreDate =  GetUTCDate()
		from #AAA
		Where #AAA.JCID = JobCollectionScore.JobCollectionID

		--Select * from #AAA
		
		Insert into JobCollectionScore (JobCollectionID, LAI, ScoreDate)
		 Select t.JCID,t.LAI, GetUTCDate() from #AAA t Left join JobCollectionScore j on j.JobCollectionID = t.JCID
		 where j.JobCollectionID is null

		 END
		 ELSE IF @SourceID = 2
		 BEGIN
		 
		 UPDATE  TalentArbor.Dbo.Requirementindicator set TAI = #AAA.LAI , ScoreDate =  GetDate()
			from #AAA
			Where #AAA.JCID = RequirementID

		 Insert into TalentArbor.Dbo.Requirementindicator (RequirementID, TAI, ScoreDate)
		 Select t.JCID, t.LAI, GetDate() from #AAA t Left join TalentArbor.Dbo.Requirementindicator j on j.RequirementID = t.JCID
		 where j.RequirementID is null



		 END



         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

