
CREATE PROCEDURE[dbo].[Usp_ML_IU_JAIScore_JobCollectionScore] 
-- =============================================
-- Author:		Sandip PAtel
-- Create date:	26 feb 2021
-- Description:	INsert and update JAI Score from ML
-- Parameters: Exec dbo.[Usp_ML_IU_JAIScore_JobCollectionScore] 
-- =============================================
-- Change history
--sr No        Date              Name             Discription 
-- 1         31 Oct 2025     Sunil Jadhav       Added Check before insert to avoid FK issue 
-- =============================================
-- Add the parameters for the stored procedure here
@JobCollectionIDs VARCHAR(max) = '',
@JAIScores  VARCHAR(max) = '',
@SourceID INT  = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

		 DECLARE @JCIDs table(ID int , JCID INT)
		 Insert into @JCIDs(ID,JCID)
            Select *  from dbo.split(@JobCollectionIDs,',')
		  option ( MaxRecursion 0 );

		 DECLARE @JAIs table(ID int , JAI decimal(5,2))
		 Insert into @JAIs(ID,JAI)
            Select *  from dbo.split(@JAIScores,',')
		  option ( MaxRecursion 0 );


		Select a.JCID, b.JAI INTO #AAA from @JCIDs a inner join @JAIs b on a.ID = b.ID

		IF @SourceID = 1
		BEGIN

		update JobCollectionScore set PAI = JAI , ScoreDate =  GetUTCDate()
		from #AAA
		Where #AAA.JCID = JobCollectionScore.JobCollectionID

		--Select * from #AAA
		
		Insert into JobCollectionScore (JobCollectionID,PAI, ScoreDate)
		 Select t.JCID,t.JAI, GetUTCDate() from #AAA t 
		 Left join JobCollectionScore j on j.JobCollectionID = t.JCID
		 INNER JOIN JobCollection JC ON JC.JobCollectionID= t.JCID
		 where j.JobCollectionID is null

		 END 
		 ELSE IF @SourceID = 2
		 BEGIN
		 
		 UPDATE  TalentArbor.Dbo.Requirementindicator set AAI = #AAA.JAI , ScoreDate =  GetDate()
			from #AAA
			Where #AAA.JCID = RequirementID

		 Insert into TalentArbor.Dbo.Requirementindicator (RequirementID, AAI, ScoreDate)
		 Select t.JCID, t.JAI, GetDate() from #AAA t 
		 Left join TalentArbor.Dbo.Requirementindicator j on j.RequirementID = t.JCID
		 where j.RequirementID is null



		 END  


         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

