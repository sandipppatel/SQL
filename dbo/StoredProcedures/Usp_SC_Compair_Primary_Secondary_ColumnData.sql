

-- =============================================  
-- Author:  <Pradeep Mohanta>  
-- Create date: <Create Date,,>  
-- Description: <Description,,>  
--exec Compair_Primary_Secondary_ColumnData 'FieldGlassJobPostingsOne','FieldGlassJobPostingsSecondary','','JobPostingID'  
-- =============================================  
CREATE PROCEDURE [Usp_SC_Compair_Primary_Secondary_ColumnData]  
 -- Add the parameters for the stored procedure here  
 @PrimeryTbName as varchar(200),  
 @SecondaryTbName as varchar(200),  
 @CompairID as varchar(300), -- if user looking single ID data compair the pass this parameter value  
 @CompairKeyFieldName as varchar(300)  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
 -----------------------------------------------  
 Declare @IDFind as varchar(300)  
 Declare @FindColumnNo as int  
 Declare @Ctr as int  
 Declare @IncrementalCtr as int  
 Declare @FindRecordCtr as int  
 Declare @sql as nvarchar(max)  
 Declare @ColumnName as varchar(100)  
 Declare @PrimeryTableColumnValue as nvarchar(max)  
 Declare @SecondaryTableColumnValue as nvarchar(max)  
  
 set @IncrementalCtr=1  
 set @Ctr=1  
 set @FindRecordCtr=1  
  
 IF OBJECT_ID(N'tempdb..#FindLocalRecord') IS NOT NULL  
 BEGIN  
   DROP TABLE #FindLocalRecord  
 END  
 CREATE TABLE #FindLocalRecord ([FindIDResult] [nvarchar] (1000),RecordStatus [nvarchar](100)) ON [PRIMARY]  
 SELECT @FindColumnNo=count(*) FROM information_schema.columns WHERE table_name =@SecondaryTbName;  
 set @sql='DECLARE Find_cursor CURSOR  
 FOR SELECT '+@CompairKeyFieldName+' FROM '+@PrimeryTbName  
 if len(@CompairID)>=1  
  begin  
   set @sql=@sql+' where '+@CompairKeyFieldName+'='''+isnull(@CompairID,'')+''''  
  end  
 exec (@sql)  
 open Find_Cursor  
 FETCH NEXT FROM Find_cursor  
 INTO @IDFind  
 WHILE @@FETCH_STATUS = 0  
  Begin  
   set @sql='select @FindRecordCtr=count(*) from '+@SecondaryTbName+' where '+@CompairKeyFieldName+'='''+@IDFind+''''  
   Exec sp_ExecuteSql @sql,N'@FindRecordCtr int out',@FindRecordCtr out  
   if @FindRecordCtr>=1  
    Begin  
     While (@Ctr<=@FindColumnNo)  
      begin  
       set @sql='select @ColumnName=ColTab.name from sys.tables Tab inner join sys.columns ColTab on ColTab.Object_id=Tab.Object_id and ColTab.column_id='+convert(varchar(10),@ctr)+'  where Tab.name='''+@PrimeryTbName+''''  
       Exec sp_ExecuteSql @sql,N'@ColumnName varchar(100) out',@ColumnName out  
       set @sql='select @PrimeryTableColumnValue='+@ColumnName+' from '+@PrimeryTbName+' where '+@CompairKeyFieldName+'='''+convert(varchar(15),@IDFind)+''''  
       Exec sp_ExecuteSql @sql,N'@PrimeryTableColumnValue varchar(max) out',@PrimeryTableColumnValue out  
       set @sql='select @SecondaryTableColumnValue='+@ColumnName+' from '+@SecondaryTbName+' where '+@CompairKeyFieldName+'='''+convert(varchar(15),@IDFind)+''''  
       Exec sp_ExecuteSql @sql,N'@SecondaryTableColumnValue varchar(max) out',@SecondaryTableColumnValue out  
       if (len(@PrimeryTableColumnValue)>0 and len(@SecondaryTableColumnValue)>0  or len(@PrimeryTableColumnValue)>0 and len(@SecondaryTableColumnValue)=0 or len(@PrimeryTableColumnValue)=0 and len(@SecondaryTableColumnValue)>0)  
         begin  
          if @PrimeryTableColumnValue<>@SecondaryTableColumnValue  
          begin  
			
			if not exists(select 1 from #FindLocalRecord where FindIDResult=@IDFind)
				BEGIN
           INSERT INTO #FindLocalRecord ([FindIDResult],[RecordStatus]) VALUES (''+@IDFind+'','Updated')
		   END
          end  
         end  
       set @PrimeryTableColumnValue=''  
       set @SecondaryTableColumnValue=''  
       set @ctr=@ctr+1  
      end  
     set @FindRecordCtr=0  
    end  
   FETCH NEXT FROM Find_cursor  
   INTO @IDFind  
   Set @ctr=1  
   set @IncrementalCtr=@IncrementalCtr+1  
  End  
 CLOSE Find_Cursor  
 DEALLOCATE Find_Cursor  
 --************************insert newly added records   
 set @sql='insert into #FindLocalRecord (FindIDResult,RecordStatus) select '+@CompairKeyFieldName+',''New Record'' from '+@SecondaryTbName+' where '+@CompairKeyFieldName+' not in (select '+@CompairKeyFieldName+' from '+@PrimeryTbName+')'  
 exec (@sql)  
 select * from #FindLocalRecord  
END

GO

